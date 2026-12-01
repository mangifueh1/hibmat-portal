import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';

class PortalShell extends StatelessWidget {
  final String title;
  final String selected;
  final String routePrefix;
  final List<(IconData, String, String)> destinations;
  final Widget child;
  final Future<void> Function()? onLogout;

  const PortalShell({
    super.key,
    required this.title,
    required this.selected,
    required this.routePrefix,
    required this.destinations,
    required this.child,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 900;
        final student = routePrefix == '/student';
        final teacher = routePrefix == '/teacher';
        final index = destinations.indexWhere((item) => item.$2 == selected);
        final safeIndex = index < 0 ? 0 : index;
        final drawer = _buildDrawer(context, index);

        if (desktop) {
          return Scaffold(
            body: Row(
              children: [
                SizedBox(
                  width: 256,
                  child: _Sidebar(
                    title: title,
                    selectedIndex: safeIndex,
                    destinations: destinations,
                    routePrefix: routePrefix,
                    onLogout: onLogout,
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 66,
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        alignment: Alignment.centerLeft,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          border: Border(
                            bottom: BorderSide(color: AppColors.border),
                          ),
                        ),
                        child: Text(
                          _pageTitle(selected),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Expanded(child: child),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          drawer: student || teacher ? null : drawer,
          appBar: AppBar(
            leading: student || teacher
                ? const Padding(
                    padding: EdgeInsets.fromLTRB(16, 10, 4, 10),
                    child: _BrandMark(size: 34),
                  )
                : Builder(
                    builder: (context) => IconButton(
                      tooltip: 'Open navigation menu',
                      icon: const Icon(Icons.menu),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
            title: Text(_pageTitle(selected)),
            actions: [
              if ((student || teacher) && onLogout != null)
                PopupMenuButton<String>(
                  tooltip: 'Account options',
                  onSelected: (value) {
                    if (value == 'logout') onLogout!();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout_outlined, size: 19),
                          SizedBox(width: 10),
                          Text('Log out'),
                        ],
                      ),
                    ),
                  ],
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: child,
          bottomNavigationBar: student || teacher
              ? NavigationBar(
                  selectedIndex: safeIndex,
                  height: 68,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  onDestinationSelected: (i) =>
                      context.go('$routePrefix/${destinations[i].$2}'),
                  destinations: destinations
                      .map(
                        (item) => NavigationDestination(
                          icon: Icon(item.$1),
                          selectedIcon: Icon(item.$1),
                          label: item.$3,
                        ),
                      )
                      .toList(),
                )
              : null,
        );
      },
    );
  }

  Widget _buildDrawer(BuildContext context, int index) {
    return NavigationDrawer(
      selectedIndex: index < 0 ? null : index,
      onDestinationSelected: (i) {
        Navigator.of(context).pop();
        context.go('$routePrefix/${destinations[i].$2}');
      },
      children: [
        _Brand(title: title),
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
          child: Text(
            'WORKSPACE',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
        ),
        ...destinations.map(
          (item) => NavigationDrawerDestination(
            icon: Icon(item.$1),
            label: Text(item.$3),
          ),
        ),
        if (onLogout != null) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 24),
          ),
          SizedBox(
            width: double.infinity,
            child: ListTile(
              leading: const Icon(
                Icons.logout_outlined,
                color: AppColors.muted,
              ),
              title: const Text('Log out'),
              onTap: onLogout,
            ),
          ),
        ],
      ],
    );
  }

  String _pageTitle(String value) => value
      .replaceAll('-', ' ')
      .split(' ')
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}

class _Sidebar extends StatelessWidget {
  final String title;
  final int selectedIndex;
  final List<(IconData, String, String)> destinations;
  final String routePrefix;
  final Future<void> Function()? onLogout;

  const _Sidebar({
    required this.title,
    required this.selectedIndex,
    required this.destinations,
    required this.routePrefix,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Brand(title: title),
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 8, 22, 10),
            child: Text(
              'WORKSPACE',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ),
          ...List.generate(destinations.length, (index) {
            final item = destinations[index];
            final active = selectedIndex == index;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: double.infinity,
                  child: ListTile(
                    selected: active,
                    selectedTileColor: const Color(0xFFFCEDEE),
                    selectedColor: AppColors.darkRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                    leading: Icon(item.$1, size: 21),
                    title: Text(
                      item.$3,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    onTap: () => context.go('$routePrefix/${item.$2}'),
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          if (onLogout != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(height: 1),
            ),
            SizedBox(
              width: double.infinity,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 22),
                leading: const Icon(
                  Icons.logout_outlined,
                  color: AppColors.muted,
                ),
                title: const Text('Log out'),
                onTap: onLogout,
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  final String title;
  const _Brand({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 16, 22),
      child: Row(
        children: [
          const _BrandMark(size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HIBMAT',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  final double size;
  const _BrandMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/hibmat_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
