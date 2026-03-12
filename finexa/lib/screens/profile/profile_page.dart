// ignore_for_file: deprecated_member_use

import 'package:finexa/models/profile_model.dart';
import 'package:finexa/providers/profile_provider.dart';
import 'package:finexa/screens/profile/edit_profile_page.dart';
import 'package:finexa/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final uid = AuthService.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    Provider.of<ProfileProvider>(context, listen: false).loadProfile(uid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0D141A),
      body: Consumer<ProfileProvider>(
        builder: (context, prov, _) {
          if (prov.loading) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.white));
          }

          final ProfileModel? p = prov.profile;
          if (p == null) {
            return Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff2ECC71),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const EditProfilePage(profile: null)),
                  );
                },
                child: const Text("Create Profile",
                    style: TextStyle(color: Colors.black)),
              ),
            );
          }

          double spent = p.spentThisMonth;
          double budget = p.monthlyBudget;
          double remain = budget - spent;
          double progress = (spent / budget).clamp(0, 1);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 40),

                // ======================================================
                //                     PROFILE AVATAR
                // ======================================================
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xff2ECC71),
                        const Color(0xff27AE60),
                      ],
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage:
                        p.photoUrl != null ? NetworkImage(p.photoUrl!) : null,
                    child: p.photoUrl == null
                        ? const Icon(Icons.person,
                            size: 60, color: Colors.white70)
                        : null,
                  ),
                ),

                const SizedBox(height: 16),

                // ======================================================
                //                   NAME + EMAIL
                // ======================================================
                Text(
                  p.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  p.email,
                  style: const TextStyle(color: Colors.white60, fontSize: 14),
                ),

                const SizedBox(height: 14),

                // ======================================================
                //                  EDIT PROFILE BUTTON
                // ======================================================
                SizedBox(
                  width: 160,
                  height: 42,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff2ECC71),
                      foregroundColor: Colors.black,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => EditProfilePage(profile: p)),
                      );
                    },
                    child: const Text(
                      "Edit Profile",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // ======================================================
                //                MONTHLY BUDGET CARD (GLASS)
                // ======================================================
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Monthly Budget Status",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Spent this month:",
                              style: TextStyle(color: Colors.white70)),
                          Text(
                            "Rp ${spent.toStringAsFixed(0)}",
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Remaining:",
                              style: TextStyle(color: Colors.white70)),
                          Text(
                            "Rp ${remain.toStringAsFixed(0)}",
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: LinearProgressIndicator(
                          minHeight: 12,
                          value: progress,
                          backgroundColor: Colors.white.withOpacity(0.15),
                          valueColor:
                              const AlwaysStoppedAnimation(Color(0xff2ECC71)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Budget: Rp ${budget.toStringAsFixed(0)}",
                        style: const TextStyle(color: Colors.white60),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // ======================================================
                //                    ABOUT SECTION
                // ======================================================
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "About",
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                ),

                const SizedBox(height: 10),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    p.about,
                    style: const TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }
}
