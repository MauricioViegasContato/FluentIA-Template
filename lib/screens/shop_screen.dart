import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../services/gamification_service.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131313),
      appBar: AppBar(
        title: Text("Item Shop", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Consumer<GamificationService>(
              builder: (_, game, __) => Row(
                children: [
                  const Icon(Icons.monetization_on, color: Colors.amber),
                  const SizedBox(width: 5),
                  Text("${game.coins}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))
                ],
              ),
            ),
          )
        ],
      ),
      body: Consumer<GamificationService>(
        builder: (context, game, child) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildSectionTitle("Power-ups"),
              _buildShopItem(
                context, 
                game,
                itemId: "streak_freeze",
                name: "Streak Freeze",
                description: "Miss a day without losing your streak!",
                icon: Icons.ac_unit,
                color: Colors.cyanAccent,
                cost: 200,
              ),
              
              const SizedBox(height: 30),
              
              _buildSectionTitle("Cosmetics"),
              _buildShopItem(
                context, 
                game,
                itemId: "dark_mode_pro",
                name: "Dark Mode Pro",
                description: "Shows you are a premium learner.",
                icon: Icons.dark_mode,
                color: Colors.purpleAccent,
                cost: 500,
              ),
              _buildShopItem(
                context, 
                game,
                itemId: "golden_avatar",
                name: "Golden Avatar",
                description: "Legendary status symbol.",
                icon: Icons.workspace_premium,
                color: Colors.amber,
                cost: 1000,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(title, style: GoogleFonts.outfit(color: Colors.white54, fontSize: 14, letterSpacing: 2)),
    );
  }

  Widget _buildShopItem(
    BuildContext context,
    GamificationService game, {
    required String itemId,
    required String name,
    required String description,
    required IconData icon,
    required Color color,
    required int cost,
  }) {
    bool isOwned = game.inventory.contains(itemId);
    bool canBuy = game.coins >= cost;

    return FadeInUp(
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(15),
          border: isOwned ? Border.all(color: Colors.greenAccent.withOpacity(0.5)) : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: GoogleFonts.outfit(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(description, style: GoogleFonts.outfit(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            if (isOwned)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.green.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                child: const Text("OWNED", style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
              )
            else
              ElevatedButton(
                onPressed: canBuy ? () => game.buyItem(itemId, cost) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  disabledBackgroundColor: Colors.grey[800],
                ),
                child: Text("$cost", style: TextStyle(color: canBuy ? Colors.black : Colors.white24, fontWeight: FontWeight.bold)),
              )
          ],
        ),
      ),
    );
  }
}
