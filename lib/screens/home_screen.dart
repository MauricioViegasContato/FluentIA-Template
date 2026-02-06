import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/conversation_provider.dart';
import '../services/gamification_service.dart';
import 'shop_screen.dart'; 
import 'call_screen.dart'; // Restored Import

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131313), // Darker background
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Bar (Stats)
            _buildTopBar(context),

            // 2. Learning Path (Timeline)
            Expanded(
              child: Consumer<GamificationService>(
                builder: (context, game, child) {
                  return ListView(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    children: [
                      _buildPathHeader(),
                      const SizedBox(height: 20),
                      
                      // Scenario 1: Free Talk (Always Open)
                      _buildPathNode(
                        context,
                        game,
                        title: "Free Talk",
                        subtitle: "Any Topic",
                        icon: Icons.public,
                        color: Colors.purpleAccent,
                        scenarioId: "free_talk",
                        isLeft: true,
                      ),
                      _buildPathConnector(),

                      // Scenario 2: Cafe (Unlocked by Default)
                      _buildPathNode(
                        context,
                        game,
                        title: "At the Cafe",
                        subtitle: "Ordering Coffee",
                        icon: Icons.coffee,
                        color: Colors.amber,
                        scenarioId: "cafe",
                        isLeft: false,
                      ),
                      _buildPathConnector(),

                      // Scenario 3: Hotel (Unlockable)
                      _buildPathNode(
                        context,
                        game,
                        title: "Hotel Check-in",
                        subtitle: "Booking a Room",
                        icon: Icons.hotel,
                        color: Colors.blueAccent,
                        scenarioId: "hotel",
                        isLeft: true,
                        unlockCost: 100, // Cost to unlock
                        unlockLevel: 2,
                      ),
                      _buildPathConnector(),

                      // Scenario 4: Interview (Hard)
                      _buildPathNode(
                        context,
                        game,
                        title: "Job Interview",
                        subtitle: "Professional",
                        icon: Icons.work,
                        color: Colors.greenAccent,
                        scenarioId: "interview",
                        isLeft: false,
                        unlockCost: 200,
                        unlockLevel: 3,
                      ),
                      
                      const SizedBox(height: 50),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen()));
        },
        backgroundColor: Colors.amber,
        icon: const Icon(Icons.shopping_cart, color: Colors.black),
        label: Consumer<GamificationService>(
           builder: (_, game, __) => Text("${game.coins} Coins", 
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)
           ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        boxShadow: [
           BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10)
        ]
      ),
      child: Consumer<GamificationService>(
        builder: (context, game, child) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               // Level Indicator
               Row(children: [
                 const Icon(Icons.shield, color: Colors.blueAccent),
                 const SizedBox(width: 8),
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text("Level ${game.level}", style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
                     SizedBox(
                       width: 100,
                       height: 4,
                       child: LinearProgressIndicator(
                         value: game.xp / (game.level * 500),
                         color: Colors.blueAccent,
                         backgroundColor: Colors.grey[800],
                       ),
                     )
                   ],
                 )
               ]),
               // Streak
               Row(children: [
                 const Icon(Icons.local_fire_department, color: Colors.orange),
                 Text("${game.streak}", style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
               ]),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPathHeader() {
    return Center(
      child: Text(
        "MY JOURNEY",
        style: GoogleFonts.outfit(
          color: Colors.white24,
          fontSize: 14,
          letterSpacing: 4,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPathConnector() {
    return SizedBox(
      height: 40,
      child: Center(
        child: Container(
          width: 2,
          color: Colors.white10,
        ),
      ),
    );
  }

  Widget _buildPathNode(
    BuildContext context,
    GamificationService game, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String scenarioId,
    required bool isLeft,
    int? unlockCost,
    int? unlockLevel,
  }) {
    bool isUnlocked = game.isUnlocked(scenarioId);
    bool canUnlock = !isUnlocked && (game.coins >= (unlockCost ?? 0) || game.level >= (unlockLevel ?? 999));

    return FadeInUp(
      child: GestureDetector(
        onTap: () {
          if (isUnlocked) {
            Provider.of<ConversationProvider>(context, listen: false).startSession(scenarioId);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const CallScreen()));
          } else if (canUnlock && unlockCost != null) {
            _showUnlockDialog(context, game, title, unlockCost, scenarioId);
          } else {
             ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(content: Text("Locked! Reach Level $unlockLevel or earn $unlockCost coins."))
             );
          }
        },
        child: Row(
          mainAxisAlignment: isUnlocked ? (isLeft ? MainAxisAlignment.start : MainAxisAlignment.end) : MainAxisAlignment.center,
          children: [
             // Spacer for alignment zigzag (only if unlocked to look cool, otherwise center)
             if (isUnlocked && !isLeft) const SizedBox(width: 40),

             Container(
               margin: const EdgeInsets.symmetric(horizontal: 20),
               width: isUnlocked ? 160 : 120, // Bigger if active
               height: isUnlocked ? 160 : 120,
               decoration: BoxDecoration(
                 shape: BoxShape.circle,
                 color: isUnlocked ? color.withOpacity(0.2) : Colors.grey[900],
                 border: Border.all(
                   color: isUnlocked ? color : Colors.grey[800]!,
                   width: isUnlocked ? 3 : 1
                 ),
                 boxShadow: isUnlocked ? [
                   BoxShadow(color: color.withOpacity(0.4), blurRadius: 20, spreadRadius: 2)
                 ] : [],
               ),
               child: Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   Icon(
                     isUnlocked ? icon : Icons.lock, 
                     size: 40, 
                     color: isUnlocked ? color : Colors.grey
                   ),
                   const SizedBox(height: 8),
                   Text(
                     title.split(' ')[0], // Short title
                     style: GoogleFonts.outfit(
                       color: isUnlocked ? Colors.white : Colors.grey,
                       fontWeight: FontWeight.bold,
                     ),
                   ),
                   if (!isUnlocked)
                     Text(
                       unlockCost != null ? "$unlockCost Coins" : "Lvl $unlockLevel",
                       style: GoogleFonts.outfit(color: Colors.amber, fontSize: 10),
                     ),
                 ],
               ),
             ),

             if (isUnlocked && isLeft) const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }

  void _showUnlockDialog(BuildContext context, GamificationService game, String title, int cost, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: Text("Unlock $title?", style: GoogleFonts.outfit(color: Colors.white)),
        content: Text("This scenario costs $cost coins.", style: GoogleFonts.outfit(color: Colors.grey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
             child: const Text("Cancel")
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            onPressed: () {
               game.unlockScenario(id, cost);
               Navigator.pop(ctx);
            },
            child: const Text("Unlock", style: TextStyle(color: Colors.black)),
          )
        ],
      )
    );
  }
}
