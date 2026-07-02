import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/browse_users_model.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/modules/spaces/provider/space_provider.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:provider/provider.dart';

class PeopleInSpaceScreen extends StatefulWidget {
  final int spaceId;
  
  const PeopleInSpaceScreen({super.key, required this.spaceId});

  @override
  State<PeopleInSpaceScreen> createState() => _PeopleInSpaceScreenState();
}

class _PeopleInSpaceScreenState extends State<PeopleInSpaceScreen> {
  List<BrowseUser> _users = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPeopleInSpace();
  }

  Future<void> _loadPeopleInSpace() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    
    try {
      final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
      // Call the API to get users in space
      final response = await spaceProvider.getUsersInSpace(
        uid: preferences.uid,
        spaceId: widget.spaceId,
      );
      
      if (response != null && response['Result'] == true) {
        final usersList = response['Users'] as List?;
        if (usersList != null) {
          _users = usersList.map((u) => BrowseUser.fromJson(u)).toList();
        }
      } else {
        _error = response?['ResponseMsg'] ?? 'Failed to load users';
      }
    } catch (e) {
      _error = 'Error: $e';
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111E28) : LColors.background,
      appBar: LAppBar(
        title: AppLocalizations.of(context)?.translate('People Inside') ?? 'People Inside',
      ),
      body: RefreshIndicator(
        onRefresh: _loadPeopleInSpace,
        color: LColors.teal,
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading && _users.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: LColors.teal),
      );
    }
    
    if (_error != null && _users.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height - 180,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: LColors.textSecondary.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                _error!,
                style: TextStyle(color: LColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadPeopleInSpace,
                style: ElevatedButton.styleFrom(
                  backgroundColor: LColors.teal,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    
    if (_users.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height - 180,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.people_outline,
                size: 64,
                color: LColors.textSecondary.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)?.translate('No one here yet') ?? 
                'No one here yet',
                style: TextStyle(
                  fontSize: 16,
                  color: LColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)?.translate('Be the first to discover others') ?? 
                'Be the first to discover others',
                style: TextStyle(
                  fontSize: 13,
                  color: LColors.textSecondary.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final user = _users[index];
        return _buildUserCard(context, user);
      },
    );
  }

  Widget _buildUserCard(BuildContext context, BrowseUser user) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasPhoto = user.profilePic != null && user.profilePic!.isNotEmpty;
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UserProfilePage(profileId: user.profileId),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? LColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(LRadius.lg),
          boxShadow: LShadows.subtle,
        ),
        child: Row(
          children: [
            // Profile Photo
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: LColors.teal, width: 2),
              ),
              child: ClipOval(
                child: hasPhoto
                    ? CustomRoundedImage(
                        imageUrl: user.profilePic!,
                        radius: 28,
                        userName: user.name ?? '',
                      )
                    : Center(
                        child: Text(
                          (user.name?.isNotEmpty == true)
                              ? user.name![0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: LColors.teal,
                          ),
                        ),
                      ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name ?? 'Unknown',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : LColors.textPrimary,
                    ),
                  ),
                  if (user.currentRole != null && user.currentRole!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      user.currentRole!,
                      style: TextStyle(
                        fontSize: 13,
                        color: LColors.teal,
                      ),
                    ),
                  ],
                  if (user.industry != null && user.industry!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      user.industry!.join(', '),
                      style: TextStyle(
                        fontSize: 12,
                        color: LColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            // Connect Icon
            Icon(
              Icons.chevron_right,
              color: LColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
