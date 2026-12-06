import 'package:material_ui/material_ui.dart';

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
    _ListItem('Inbox', Icons.inbox_outlined, () => _open('Inbox')),
    _ListItem(
      'Today',
      Icons.calendar_view_month_outlined,
      () => _open('Today'),
    ),
    _ListItem('Week', Icons.calendar_view_month_outlined, () => _open('Week')),
    _ListItem(
      'All tasks',
      Icons.check_circle_outline,
      () => _open('All tasks'),
    ),
    _ListItem('All lists', Icons.list_alt_outlined, () => _open('All lists')),
    _ListItem('Meetings', Icons.mic, () => _open('Meetings')),
  ];

  void _open(String name) {
    // TODO: replace with your navigation, e.g. Navigator.push(...)
    debugPrint('Tapped $name');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const _TopBar(),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final item in _items) _ListButton(item: item),
                  const SizedBox(height: 24),
                  _FavoritesHeader(
                    open: _favoritesOpen,
                    onToggle: () =>
                        setState(() => _favoritesOpen = !_favoritesOpen),
                    onAdd: () => debugPrint('Add favorite'),
                  ),
                  if (_favoritesOpen)
                    _ListButton(
                      item: _ListItem(
                        'Getting Started',
                        null,
                        () => _open('Getting Started'),
                        emoji: '👋',
                      ),
                    ),
                ],
              ),
            ),
            const _BottomBar(),
          ],
        ),
      ),
    );
  }
}

class _ListItem {
  final String title;
  final IconData? icon;
  final VoidCallback onTap;
  final String? emoji;
  _ListItem(this.title, this.icon, this.onTap, {this.emoji});
}

class _ListButton extends StatelessWidget {
  final _ListItem item;
  const _ListButton({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: item.emoji != null
                  ? Text(item.emoji!, style: const TextStyle(fontSize: 20))
                  : Icon(item.icon, color: AppColors.accentColor2, size: 22),
            ),
            const SizedBox(width: 16),
            Text(
              item.title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          // Settings
          InkWell(
            onTap: () => debugPrint('Settings'),
            customBorder: const CircleBorder(),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: const Icon(
                Icons.settings_outlined,
                color: AppColors.textSecondary,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Search
          Expanded(
            child: InkWell(
              onTap: () => debugPrint('Search'),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.search,
                      color: AppColors.textSecondary,
                      size: 22,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Search',
                      style: TextStyle(color: AppColors.textHint, fontSize: 17),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Avatar
          InkWell(
            onTap: () => debugPrint('Profile'),
            customBorder: const CircleBorder(),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.inputBorder),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: _avatarGreen,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text(
                  'CB',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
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
      padding: const EdgeInsets.symmetric(vertical: 10),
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
                size: 28,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: InkWell(
              onTap: () => debugPrint('Create new'),
              borderRadius: BorderRadius.circular(28),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.darkButtonBackground,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(
                  Icons.add,
                  color: AppColors.darkButtonForeground,
                  size: 28,
                ),
              ),
            ),
          ),
          Expanded(
            child: IconButton(
              onPressed: () => debugPrint('Notifications'),
              icon: const Icon(
                Icons.notifications_none,
                color: AppColors.textSecondary,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
