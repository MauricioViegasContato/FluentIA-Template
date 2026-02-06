import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/conversation_provider.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ConversationProvider>(context, listen: false);
    final corrections = provider.sessionCorrections;

    // Calculate a mock score based on corrections (fewer corrections = higher score)
    // Base 100, minus 10 per correction
    int score = (100 - (corrections.length * 10)).clamp(0, 100);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              FadeInDown(
                child: Text(
                  "Session Complete!",
                  style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 40),
              
              // Score Circle
              ZoomIn(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _getScoreColor(score), width: 4),
                  ),
                  child: Center(
                    child: Text(
                      "$score",
                      style: GoogleFonts.outfit(
                        color: _getScoreColor(score),
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Fluency Score",
                style: GoogleFonts.outfit(color: Colors.grey),
              ),
              const SizedBox(height: 40),

              // Feedback List
              Expanded(
                child: corrections.isEmpty
                    ? Center(
                        child: Text(
                          "Perfect! No need for corrections.",
                          style: GoogleFonts.outfit(color: Colors.greenAccent),
                        ),
                      )
                    : ListView.builder(
                        itemCount: corrections.length,
                        itemBuilder: (context, index) {
                          return FadeInLeft(
                            delay: Duration(milliseconds: index * 200),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2C2C2C),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.lightbulb,
                                      color: Colors.orange, size: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      corrections[index],
                                      style: GoogleFonts.outfit(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: Text(
                    "Back to Home",
                    style: GoogleFonts.outfit(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 90) return Colors.greenAccent;
    if (score >= 70) return Colors.amber;
    return Colors.redAccent;
  }
}
