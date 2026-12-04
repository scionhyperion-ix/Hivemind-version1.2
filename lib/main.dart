import 'services/scheduled_backup_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'views/dashboard.dart';
import 'views/members.dart';
import 'views/fronting.dart';
import 'views/journal.dart';
import 'views/analytics.dart';
import 'views/settings.dart';
import 'widgets/app_lock_wrapper.dart';
import 'widgets/data_maintenance_gate.dart';
import 'services/data_maintenance.dart';
import 'services/backup_service.dart';
import 'views/inner_chat.dart';
import 'services/encryption.dart';
import 'services/accessibility_service.dart';
import 'services/page_names_service.dart';
import 'services/fronting_notification_service.dart';
import 'views/stats_page.dart';
import 'database/database.dart';

late AppDatabase db;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  db = AppDatabase();
  PaintingBinding.instance.imageCache.maximumSizeBytes = 50 * 1024 * 1024;
  PaintingBinding.instance.imageCache.maximumSize = 100;
  runApp(const _Startup());
}

class _Startup extends StatefulWidget {
  const _Startup();
  @override
  State<_Startup> createState() => _StartupState();
}

class _StartupState extends State<_Startup> {
  bool _ready = false;
  bool _failed = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      await BackupService.instance.recoverPendingOperations();
      await EncryptionService.instance.init();
      await EncryptionService.instance.migrateLegacyJournalEntries(db);
      await AccessibilityService.instance.init();
      await PageNamesService.instance.init();
      await FrontingNotificationService.instance.init();
      try {
        await ScheduledBackupService.initialize();
      } catch (_) {}
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: _failed
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Unable to open your local data safely.'),
                      const Text('Check storage access and try again.'),
                      TextButton(onPressed: _load, child: const Text('Retry')),
                    ],
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      );
    }
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: AccessibilityService.instance),
        ChangeNotifierProvider.value(value: PageNamesService.instance),
        ChangeNotifierProvider.value(
          value: FrontingNotificationService.instance,
        ),
      ],
      child: const MultiplicityApp(),
    );
  }
}

ThemeData _buildTheme(AccessibilityService a11y) {
  return ThemeData(
    colorScheme: a11y.colorScheme,
    scaffoldBackgroundColor: a11y.scaffoldBackground,
    fontFamily: a11y.fontFamily,
    useMaterial3: true,
    appBarTheme: AppBarTheme(
      backgroundColor: a11y.cardBackground2,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: a11y.primaryColor),
      titleTextStyle: TextStyle(
        color: a11y.primaryText,
        fontWeight: FontWeight.w800,
        fontSize: 20,
        fontFamily: a11y.fontFamily,
      ),
    ),
    drawerTheme: DrawerThemeData(backgroundColor: a11y.cardBackground2),
    navigationDrawerTheme: NavigationDrawerThemeData(
      backgroundColor: a11y.cardBackground2,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: a11y.cardBackground,
      titleTextStyle: TextStyle(
        color: a11y.primaryText,
        fontWeight: FontWeight.w700,
        fontSize: 18,
        fontFamily: a11y.fontFamily,
      ),
      contentTextStyle: TextStyle(
        color: a11y.secondaryText,
        fontFamily: a11y.fontFamily,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: a11y.inputFill,
      labelStyle: TextStyle(color: a11y.secondaryText),
      hintStyle: TextStyle(color: a11y.secondaryText),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: a11y.primaryText),
      bodyMedium: TextStyle(color: a11y.primaryText),
      bodySmall: TextStyle(color: a11y.secondaryText),
      titleLarge: TextStyle(color: a11y.primaryText),
      titleMedium: TextStyle(color: a11y.primaryText),
      titleSmall: TextStyle(color: a11y.secondaryText),
    ),
    dividerColor: a11y.dividerColor,
    cardColor: a11y.cardBackground,
  );
}

class MultiplicityApp extends StatelessWidget {
  const MultiplicityApp({super.key});

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final theme = _buildTheme(a11y);

    return ListenableBuilder(
      listenable: DataMaintenance.instance,
      builder: (context, _) => MaterialApp(
        key: ValueKey(DataMaintenance.instance.generation),
        title: 'Multiplicity',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: theme,
        darkTheme: theme,
        builder: (context, child) {
          final a11y = AccessibilityService.instance;
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(a11y.textScaleFactor)),
            child: AppLockWrapper(child: DataMaintenanceGate(child: child!)),
          );
        },
        home: const MainShell(),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final VoidCallback? onLockStateChanged;
  const MainShell({super.key, this.onLockStateChanged});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  final _membersKey = GlobalKey<MembersPageState>();

  static const List<IconData> _navIcons = [
    Icons.dashboard_outlined,
    Icons.people_outlined,
    Icons.swap_horiz_outlined,
    Icons.book_outlined,
    Icons.bar_chart_outlined,
    Icons.insights_outlined,
    Icons.chat_bubble_outline,
    Icons.settings_outlined,
  ];
  static const int _moreStartIndex = 4;

  void _openMoreSheet(AccessibilityService a11y, PageNamesService pageNames) {
    showModalBottomSheet(
      context: context,
      backgroundColor: a11y.cardBackground2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => PopScope(
        canPop: !a11y.backOpensMenu,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          SystemNavigator.pop();
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = _moreStartIndex; i < _navIcons.length; i++)
                  ListTile(
                    leading: Icon(_navIcons[i], color: a11y.primaryColor),
                    title: Text(
                      pageNames.labelAt(i),
                      style: TextStyle(
                        color: a11y.primaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: _selectedIndex == i
                        ? Icon(Icons.check, color: a11y.primaryColor, size: 18)
                        : null,
                    onTap: () {
                      setState(() => _selectedIndex = i);
                      Navigator.pop(sheetContext);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final pageNames = context.watch<PageNamesService>();
    final inSelectionMode = _membersKey.currentState?.selectionMode == true;
    final inMoreSection = _selectedIndex >= _moreStartIndex;
    final showAppBar = _selectedIndex != 0;

    final pages = <Widget>[
      DashboardPage(
        onNavigateToJournal: () => setState(() => _selectedIndex = 3),
      ),
      MembersPage(key: _membersKey),
      const FrontingPage(),
      const JournalPage(),
      const AnalyticsPage(),
      const StatsPage(),
      const InnerChatPage(),
      SettingsPage(onLockStateChanged: widget.onLockStateChanged),
    ];

    return PopScope(
      canPop: !a11y.backOpensMenu,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _openMoreSheet(a11y, pageNames);
      },
      child: Scaffold(
        appBar: showAppBar
            ? AppBar(
                backgroundColor: a11y.cardBackground2,
                surfaceTintColor: Colors.transparent,
                title: Text(
                  pageNames.labelAt(_selectedIndex),
                  style: TextStyle(
                    color: a11y.primaryText,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
                iconTheme: IconThemeData(color: a11y.primaryColor),
                actions: [
                  if (_selectedIndex == 1)
                    IconButton(
                      icon: Icon(
                        inSelectionMode ? Icons.close : Icons.checklist,
                        color: inSelectionMode
                            ? const Color(0xFFFF6B6B)
                            : a11y.primaryColor,
                      ),
                      onPressed: () {
                        setState(() {
                          if (inSelectionMode) {
                            _membersKey.currentState?.exitSelectionMode();
                          } else {
                            _membersKey.currentState?.enterSelectionMode();
                          }
                        });
                      },
                      tooltip: inSelectionMode
                          ? 'Cancel selection'
                          : 'Select members',
                    ),
                ],
              )
            : null,
        body: IndexedStack(index: _selectedIndex, children: pages),
        bottomNavigationBar: NavigationBar(
          backgroundColor: a11y.cardBackground2,
          indicatorColor: a11y.primaryColor.withValues(alpha: 0.2),
          selectedIndex: inMoreSection ? 4 : _selectedIndex,
          onDestinationSelected: (index) {
            if (index == 4) {
              _openMoreSheet(a11y, pageNames);
            } else {
              setState(() => _selectedIndex = index);
            }
          },
          destinations: [
            NavigationDestination(
              icon: Icon(_navIcons[0], color: a11y.secondaryText),
              selectedIcon: Icon(_navIcons[0], color: a11y.primaryColor),
              label: pageNames.labelAt(0),
            ),
            NavigationDestination(
              icon: Icon(_navIcons[1], color: a11y.secondaryText),
              selectedIcon: Icon(_navIcons[1], color: a11y.primaryColor),
              label: pageNames.labelAt(1),
            ),
            NavigationDestination(
              icon: Icon(_navIcons[2], color: a11y.secondaryText),
              selectedIcon: Icon(_navIcons[2], color: a11y.primaryColor),
              label: pageNames.labelAt(2),
            ),
            NavigationDestination(
              icon: Icon(_navIcons[3], color: a11y.secondaryText),
              selectedIcon: Icon(_navIcons[3], color: a11y.primaryColor),
              label: pageNames.labelAt(3),
            ),
            NavigationDestination(
              icon: Icon(
                Icons.more_horiz,
                color: inMoreSection ? a11y.primaryColor : a11y.secondaryText,
              ),
              label: 'More',
            ),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }
}
