import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/conversation_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'summary_screen.dart';

class CallScreen extends StatefulWidget {
  const CallScreen({Key? key}) : super(key: key);

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  bool _isKeyboardVisible = false;
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleTextSubmit(ConversationProvider provider) {
    if (_textController.text.trim().isNotEmpty) {
      provider.sendText(_textController.text.trim());
      _textController.clear();
      setState(() {
        _isKeyboardVisible = false;
      });
      FocusScope.of(context).unfocus(); // Close keyboard
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ConversationProvider>(context);

    // Auto-scroll when keyboard opens
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: true, // Allow UI to move up
      appBar: AppBar(
        title: Text("Conversation", style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w300)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            provider.stopListening();
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F2027), // Deep Night
              Color(0xFF203A43), // Midnight
              Color(0xFF2C5364), // Horizon
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 1. AI Visualizer Area (Dynamic Breathing)
              Expanded(
                flex: _isKeyboardVisible ? 2 : 5, // Shrink when keyboard open
                child: Center(
                  child: _buildVisualizer(provider.state),
                ),
              ),

              // 2. Feedback / Chat Area (Glassmorphism)
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: SingleChildScrollView(
                    reverse: true, // Auto-scroll to bottom
                    child: Column(
                      children: [
                        if (provider.correction.isNotEmpty)
                          FadeInDown(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B6B).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFFF6B6B)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.auto_fix_high, color: Color(0xFFFF6B6B), size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      provider.correction,
                                      style: GoogleFonts.outfit(color: const Color(0xFFFF6B6B), fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          Text(
                            provider.state == ConversationState.listening
                                ? (_textController.text.isNotEmpty ? "Typing..." : (provider.userText.isEmpty ? "Listening..." : provider.userText))
                                : provider.aiText,
                             style: GoogleFonts.outfit(
                               color: Colors.white.withOpacity(0.95),
                               fontSize: 22,
                               height: 1.4,
                               fontWeight: FontWeight.w500
                             ),
                             textAlign: TextAlign.center,
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Controls / Input Area
              Padding(
                padding: EdgeInsets.only(bottom: _isKeyboardVisible ? MediaQuery.of(context).viewInsets.bottom + 10 : 20),
                child: _isKeyboardVisible 
                  ? _buildTextInput(provider) 
                  : _buildControls(context, provider),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextInput(ConversationProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
           Expanded(
             child: TextField(
               controller: _textController,
               focusNode: _focusNode,
               style: const TextStyle(color: Colors.white),
               onSubmitted: (_) => _handleTextSubmit(provider),
               decoration: InputDecoration(
                 hintText: "Type your message...",
                 hintStyle: const TextStyle(color: Colors.white54),
                 filled: true,
                 fillColor: Colors.white.withOpacity(0.1),
                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                 contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
               ),
             ),
           ),
           const SizedBox(width: 10),
           _buildCircleButton(
             onTap: () => _handleTextSubmit(provider),
             icon: Icons.send_rounded,
             color: Colors.white,
             backgroundColor: Colors.blueAccent,
             borderColor: Colors.blueAccent,
             size: 50
           ),
           const SizedBox(width: 10),
           _buildCircleButton(
             onTap: () {
               setState(() => _isKeyboardVisible = false);
               FocusScope.of(context).unfocus();
             },
             icon: Icons.mic_rounded, // Switch back to Mic
             color: Colors.white,
             backgroundColor: Colors.white.withOpacity(0.1),
             borderColor: Colors.transparent,
             size: 50
           ),
        ],
      ),
    );
  }

  Widget _buildVisualizer(ConversationState state) {
    Color glowColor;
    double scale;
    
    switch (state) {
      case ConversationState.listening:
        glowColor = const Color(0xFF00E676); // Neon Green
        scale = 1.2;
        break;
      case ConversationState.processing:
        glowColor = const Color(0xFF2979FF); // Electric Blue
        scale = 1.0;
        break;
      case ConversationState.speaking:
        glowColor = const Color(0xFFD500F9); // Electric Purple
        scale = 1.3;
        break;
      default:
        glowColor = Colors.grey;
        scale = 1.0;
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer Glow Rings
        if (state != ConversationState.idle)
          Pulse(
            infinite: true,
            duration: const Duration(seconds: 2),
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: glowColor.withOpacity(0.2), width: 1),
              ),
            ),
          ),
          
        // Main Core
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 140 * scale,
          height: 140 * scale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
               colors: [glowColor.withOpacity(0.8), glowColor.withOpacity(0.2)],
            ),
            boxShadow: [
               BoxShadow(
                 color: glowColor.withOpacity(0.6),
                 blurRadius: 30 * scale,
                 spreadRadius: 5
               )
            ]
          ),
          child: Icon(
            state == ConversationState.listening ? Icons.mic : Icons.graphic_eq,
            size: 60,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildControls(BuildContext context, ConversationProvider provider) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // End Session Button
            _buildCircleButton(
              onTap: () {
                 provider.stopListening();
                 Navigator.pushReplacement(
                   context, 
                   MaterialPageRoute(builder: (_) => const SummaryScreen())
                 );
              },
              icon: Icons.close_rounded,
              color: Colors.white,
              backgroundColor: Colors.redAccent.withOpacity(0.2),
              borderColor: Colors.redAccent,
              size: 55,
            ),
            
            // Interaction Trigger (Manual Toggle)
            GestureDetector(
             onTap: () {
                if (provider.state == ConversationState.listening) {
                  provider.stopListening(); // Stop manually
                } else {
                  provider.startListening();
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2
                    )
                  ]
                ),
                child: Icon(
                  provider.state == ConversationState.listening 
                    ? Icons.stop_rounded
                    : Icons.mic_rounded,
                  color: Colors.black,
                  size: 38,
                ),
              ),
            ),

            // Keyboard Toggle
            _buildCircleButton(
              onTap: () {
                setState(() => _isKeyboardVisible = true);
                Future.delayed(const Duration(milliseconds: 100), () {
                  FocusScope.of(context).requestFocus(_focusNode);
                });
                // Stop listening if switching to keyboard to avoid conflict
                if (provider.state == ConversationState.listening) {
                  provider.stopListening();
                }
              },
              icon: Icons.keyboard_rounded,
              color: Colors.white,
              backgroundColor: Colors.white.withOpacity(0.1),
              borderColor: Colors.white.withOpacity(0.3),
              size: 55,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          provider.state == ConversationState.listening 
              ? "Listening... Tap to Stop" 
              : "Tap Mic or Keyboard to Start",
          style: GoogleFonts.outfit(color: Colors.white54, fontSize: 13, letterSpacing: 1.2),
        )
      ],
    );
  }
  
  Widget _buildCircleButton({
    required VoidCallback onTap,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required Color borderColor,
    required double size,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      ),
    );
  }
}
