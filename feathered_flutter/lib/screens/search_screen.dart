import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../models/user_model.dart';
import '../services/user_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/feathered_avatar.dart';

class SearchScreen extends StatefulWidget {
  final AppController controller;

  const SearchScreen({super.key, required this.controller});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  List<User> _userResults = [];
  bool _loading = false;

  Future<void> _search(String q) async {
    final clean = q.trim();
    if (clean.isEmpty) {
      setState(() => _userResults = []);
      return;
    }
    setState(() => _loading = true);
    final users = await UserApiService.instance.fetchUsers(search: clean, limit: 25);
    if (mounted) {
      setState(() {
        _userResults = users;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: widget.controller.navigateBack),
        title: TextField(
          controller: _query,
          autofocus: true,
          onChanged: _search,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search people, #hashtags...',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
            filled: false,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                if (_query.text.trim().startsWith('#'))
                  ListTile(
                    leading: CircleAvatar(backgroundColor: c.bgBlueTint, child: Icon(Icons.tag_rounded, color: c.primaryBlue)),
                    title: Text('Explore ${_query.text.trim()}', style: TextStyle(fontWeight: FontWeight.w700, color: c.textPrimary)),
                    onTap: () => widget.controller.openHashtag(_query.text.trim()),
                  ),
                ..._userResults.map((u) => ListTile(
                      onTap: () => widget.controller.openUserProfile(u),
                      leading: FeatheredAvatar(name: u.name, imageUrl: u.profileImageUrl, size: 44),
                      title: Row(
                        children: [
                          Text(u.name, style: TextStyle(fontWeight: FontWeight.w700, color: c.textPrimary)),
                          if (u.isVerified) ...[const SizedBox(width: 4), const VerifiedBadge(size: 14)],
                        ],
                      ),
                      subtitle: Text('@${u.username.replaceFirst('@', '')}', style: TextStyle(color: c.textSecondary)),
                    )),
              ],
            ),
    );
  }
}
