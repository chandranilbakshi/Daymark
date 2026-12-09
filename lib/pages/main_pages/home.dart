import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'collection_screen.dart';
import '../../theme/app_colors.dart';

// Only color not in AppColors (avatar placeholder)
const _avatarGreen = Color(0xFF8BC34A);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _favoritesOpen = true;

  late final List<_ListItem> _items = [
    _ListItem(
      'Inbox',
      Icons.inbox_outlined,
      () => _openCollection(CollectionView.inbox),
    ),
    _ListItem(
      'Today',
      Icons.calendar_view_month_outlined,
      () => _openCollection(CollectionView.today),
    ),
    _ListItem('Week', Icons.calendar_view_month_outlined, () => _open('Week')),
    _ListItem(
      'All tasks',
      Icons.check_circle_outline,
      () => _openCollection(CollectionView.tasks),
    ),
    _ListItem(
      'All lists',
      Icons.list_alt_outlined,
      () => _openCollection(CollectionView.lists),
    ),
    _ListItem('Meetings', Icons.mic, () => _open('Meetings')),
  ];

  void _open(String name) {
    debugPrint('Tapped $name');
  }

  void _openCollection(CollectionView view) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => CollectionScreen(view: view),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const _TopBar(),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final item in _items) _buildListTile(item),
                    const SizedBox(height: 24),
                    _FavoritesHeader(
                      open: _favoritesOpen,
                      onToggle: () =>
                          setState(() => _favoritesOpen = !_favoritesOpen),
                      onAdd: () => debugPrint('Add favorite'),
                    ),
                    if (_favoritesOpen)
                      _buildListTile(
                        _ListItem(
                          'Getting Started',
                          Icons.waving_hand,
                          () => _open('Getting Started'),
                        ),
                      ),
                  ],
                ),
              ),
              const _BottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListTile(_ListItem item) {
    return Theme(
      data: Theme.of(context).copyWith(
        highlightColor: const Color(0x55444358),
        splashColor: Colors.transparent,
      ),
      child: ListTile(
        onTap: item.onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        splashColor: Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        minTileHeight: 42,
        minLeadingWidth: 0,
        leading: Icon(item.icon, color: AppColors.accentColor2, size: 20),
        title: Text(
          item.title,
          style: const TextStyle(
            fontFamily: 'Inter',
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _ListItem {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  _ListItem(this.title, this.icon, this.onTap);
}

class _TopBar extends StatefulWidget {
  const _TopBar();

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() => setState(() {});

  @override
  void dispose() {
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Settings
          IconButton(
            onPressed: () => debugPrint('Settings'),
            icon: const Icon(Icons.settings_outlined, size: 22),
            style: IconButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: EdgeInsets.zero,
              minimumSize: const Size(40, 40),
              maximumSize: const Size(40, 40),
              side: const BorderSide(color: AppColors.inputBorder, width: 1.5),
              shape: const CircleBorder(),
            ),
          ),
          const SizedBox(width: 5),
          // Search
          Expanded(
            child: TextField(
              controller: _searchController,
              cursorColor: AppColors.textPrimary,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 15,
              ),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: const TextStyle(
                  fontFamily: 'Inter',
                  color: AppColors.textHint,
                  fontSize: 15,
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 8,
                ),
                prefixIcon: Padding(
                  padding: EdgeInsetsDirectional.only(start: 16, end: 0),
                  child: const Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: _searchController.clear,
                        icon: const Icon(Icons.close, size: 18),
                        color: AppColors.textSecondary,
                        visualDensity: VisualDensity.compact,
                      ),
                suffixIconConstraints: const BoxConstraints(),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(
                    color: AppColors.inputBorder,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(
                    color: AppColors.inputFocusedBorder,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
          // Avatar
          IconButton(
            onPressed: () => debugPrint('Profile'),
            icon: Container(
              width: 25,
              height: 25,
              decoration: const BoxDecoration(
                color: _avatarGreen,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                'CB',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            style: IconButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: EdgeInsets.zero,
              minimumSize: const Size(40, 40),
              maximumSize: const Size(40, 40),
              side: const BorderSide(color: AppColors.inputBorder, width: 1.5),
              shape: const CircleBorder(),
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoritesHeader extends StatelessWidget {
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onAdd;
  const _FavoritesHeader({
    required this.open,
    required this.onToggle,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.star,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Favorites',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textSecondary,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    open
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_right,
                    color: AppColors.textSecondary,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: onAdd,
            icon: const Icon(
              Icons.add,
              color: AppColors.textSecondary,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.accentColor1, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.home_rounded,
                color: AppColors.textPrimary,
                size: 32,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: InkWell(
                onTap: () => debugPrint('Create new'),
                borderRadius: BorderRadius.circular(28),
                child: Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: AppColors.darkButtonBackground,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: AppColors.darkButtonForeground,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: IconButton(
              onPressed: () => debugPrint('Notifications'),
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.textSecondary,
                size: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
