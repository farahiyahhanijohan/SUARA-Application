import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'dart:convert';

import 'package:path_provider/path_provider.dart';

void main() {
  runApp(RuralFeedbackApp());
}

class RuralFeedbackApp extends StatelessWidget {
  const RuralFeedbackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SUARA - Rural Feedback System',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        fontFamily: 'Poppins',
      ),
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => StartScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 800;
    final logoSize = isTablet ? screenWidth * 0.6 : screenWidth * 0.35;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF8B4513),
              Color(0xFFD2691E),
              Color(0xFF000000),
            ],
          ),
        ),
        child: Center(
          child: SizedBox(
            width: logoSize,
            height: logoSize,
            child: Image.asset(
              'assets/suara_logo.png',
              width: logoSize,
              height: logoSize,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  StartScreenState createState() => StartScreenState();
}

class StartScreenState extends State<StartScreen> {
  late FlutterTts flutterTts;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    initTTS();
  }

  void initTTS() async {
    flutterTts = FlutterTts();

    try {
      // Basic settings
      await flutterTts.setVolume(1.0);
      await flutterTts.setPitch(1.0);

      // Try to set Malay language
      await flutterTts.setLanguage("ms-MY");

      // Set handlers
      flutterTts.setStartHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = true;
          });
        }
      });

      flutterTts.setCompletionHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = false;
          });
        }
      });

      flutterTts.setErrorHandler((message) {
        if (mounted) {
          setState(() {
            isPlaying = false;
          });
        }
      });

      // Auto-play welcome message with longer delay
      Future.delayed(Duration(milliseconds: 100), () {
        if (mounted) {
          speakWelcome();
        }
      });

    } catch (e) {
      if (kDebugMode) {
        print("TTS error: $e");
      }
    }
  }

  void speakWelcome() async {
    if (!isPlaying && mounted) {
      try {
        // First: Play Malay version
        await flutterTts.setLanguage("ms-MY");
        await flutterTts.setVolume(1.0);
        await flutterTts.setSpeechRate(0.5);
        await flutterTts.setPitch(1.0);
        await flutterTts.speak("Selamat Datang Ke Aplikasi SUARA. Sila tekan butang start untuk arahan seterusnya.");

        if (kDebugMode) {
          print("Playing Malay welcome message");
        }

        // Wait 1.5 seconds, then play English version
        Future.delayed(Duration(milliseconds: 6500), () {
          if (mounted) {
            speakEnglishWelcome();
          }
        });

      } catch (e) {
        if (kDebugMode) {
          print("Malay auto-play failed: $e");
        }
        // If Malay fails, go straight to English
        speakEnglishWelcome();
      }
    }
  }

  void speakEnglishWelcome() async {
    if (mounted) {
      try {
        await flutterTts.setLanguage("en-US");
        await flutterTts.setVolume(1.0);
        await flutterTts.setSpeechRate(0.5);
        await flutterTts.setPitch(1.0);
        await flutterTts.speak("Welcome to SUARA Application. Please tap START for next instruction.");

        if (kDebugMode) {
          print("Playing English welcome message");
        }
      } catch (e) {
        if (kDebugMode) {
          print("English auto-play failed: $e");
        }
      }
    }
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 800;
    final logoSize = isTablet ? screenWidth * 0.6 : screenWidth * 0.35;
    final buttonHeight = isTablet ? 72.0 : 56.0;
    final buttonFontSize = isTablet ? 28.0 : 20.0;
    final horizontalPadding = isTablet ? screenWidth * 0.2 : 40.0;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF8B4513),
              Color(0xFFD2691E),
              Color(0xFF000000),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Spacer(flex: 2),
              // Logo
              SizedBox(
                width: logoSize,
                height: logoSize,
                child: Image.asset(
                  'assets/suara_logo.png',
                  width: logoSize,
                  height: logoSize,
                  fit: BoxFit.contain,
                ),
              ),
              Spacer(flex: 2),
              // Controls
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Column(
                  children: [
                    // Voice indicator
                    if (isPlaying)
                      Container(
                        margin: EdgeInsets.only(bottom: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.volume_up,
                              color: Colors.white,
                              size: isTablet ? 28 : 24,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Playing welcome message...',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: isTablet ? 16 : 14,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Replay button
                    GestureDetector(
                      onTap: () {
                        // Stop any current speech and replay both languages
                        flutterTts.stop().then((_) {
                          speakWelcome();
                        });
                      },
                      child: Container(
                        width: isTablet ? 80 : 60,
                        height: isTablet ? 80 : 60,
                        margin: EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.volume_up,
                          color: Colors.white,
                          size: isTablet ? 32 : 28,
                        ),
                      ),
                    ),

                    // Start button
                    GestureDetector(
                      onTap: () {
                        flutterTts.stop();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => LanguageSelectionScreen()),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        height: buttonHeight,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(buttonHeight / 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            'Start →',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: buttonFontSize,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isTablet ? 80 : 60),
            ],
          ),
        ),
      ),
    );
  }
}

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  LanguageSelectionScreenState createState() => LanguageSelectionScreenState();
}

class LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  late FlutterTts flutterTts;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    initTTS();
  }

  void initTTS() async {
    flutterTts = FlutterTts();

    try {
      // Basic settings
      await flutterTts.setVolume(1.0);
      await flutterTts.setSpeechRate(0.6);
      await flutterTts.setPitch(1.0);

      // Set handlers
      flutterTts.setStartHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = true;
          });
        }
      });

      flutterTts.setCompletionHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = false;
          });
        }
      });

      flutterTts.setErrorHandler((message) {
        if (mounted) {
          setState(() {
            isPlaying = false;
          });
        }
      });

      // Auto-play language selection message
      Future.delayed(Duration(milliseconds: 100), () {
        if (mounted) {
          speakLanguageSelection();
        }
      });

    } catch (e) {
      if (kDebugMode) {
        print("TTS error: $e");
      }
    }
  }

  void speakLanguageSelection() async {
    if (!isPlaying && mounted) {
      try {
        // First: Play Malay version
        await flutterTts.setLanguage("ms-MY");
        await flutterTts.setVolume(1.0);
        await flutterTts.setSpeechRate(0.4);
        await flutterTts.setPitch(1.0);
        await flutterTts.speak("Sila pilih bahasa anda");

        if (kDebugMode) {
          print("Playing Malay language selection message");
        }

        // Wait 3 seconds, then play English version
        Future.delayed(Duration(milliseconds: 2000), () {
          if (mounted) {
            speakEnglishLanguageSelection();
          }
        });

      } catch (e) {
        if (kDebugMode) {
          print("Malay language selection failed: $e");
        }
        // If Malay fails, go straight to English
        speakEnglishLanguageSelection();
      }
    }
  }

  void speakEnglishLanguageSelection() async {
    if (mounted) {
      try {
        await flutterTts.setLanguage("en-US");
        await flutterTts.setVolume(1.0);
        await flutterTts.setSpeechRate(0.5);
        await flutterTts.setPitch(1.0);
        await flutterTts.speak("Choose your language");

        if (kDebugMode) {
          print("Playing English language selection message");
        }
      } catch (e) {
        if (kDebugMode) {
          print("English language selection failed: $e");
        }
      }
    }
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 800;
    final titleFontSize = isTablet ? 40.0 : 28.0;
    final subtitleFontSize = isTablet ? 22.0 : 16.0;
    final buttonHeight = isTablet ? 80.0 : 64.0;
    final buttonFontSize = isTablet ? 24.0 : 18.0;
    final horizontalPadding = isTablet ? screenWidth * 0.15 : 24.0;
    final buttonSpacing = isTablet ? 24.0 : 16.0;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2E4F3E),
              Color(0xFF1A2F23),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(horizontalPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Spacer(flex: 2),
                Text(
                  'Sila pilih\nbahasa anda.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: isTablet ? 24 : 16),
                Text(
                  'Choose your language.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: subtitleFontSize,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                Spacer(flex: 2),
                Column(
                  children: [
                    // Malay button
                    GestureDetector(
                      onTap: () => _selectLanguage(context, 'ms'),
                      child: Container(
                        width: double.infinity,
                        height: buttonHeight,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(buttonHeight / 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: isTablet ? 40 : 32,
                              height: isTablet ? 30 : 24,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: Colors.red,
                              ),
                              child: Center(
                                child: Text(
                                  '🇲🇾',
                                  style: TextStyle(fontSize: isTablet ? 20 : 16),
                                ),
                              ),
                            ),
                            SizedBox(width: isTablet ? 16 : 12),
                            Text(
                              'B. MELAYU',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: buttonFontSize,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: buttonSpacing),
                    // English button
                    GestureDetector(
                      onTap: () => _selectLanguage(context, 'en'),
                      child: Container(
                        width: double.infinity,
                        height: buttonHeight,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(buttonHeight / 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: isTablet ? 40 : 32,
                              height: isTablet ? 30 : 24,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: Colors.blue,
                              ),
                              child: Center(
                                child: Text(
                                  '🇬🇧',
                                  style: TextStyle(fontSize: isTablet ? 20 : 16),
                                ),
                              ),
                            ),
                            SizedBox(width: isTablet ? 16 : 12),
                            Text(
                              'ENGLISH',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: buttonFontSize,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Spacer(flex: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectLanguage(BuildContext context, String languageCode) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FeedbackMenuScreen(languageCode: languageCode),
      ),
    );
  }
}

class FeedbackMenuScreen extends StatefulWidget {
  final String languageCode;

  const FeedbackMenuScreen({super.key, required this.languageCode});

  @override
  FeedbackMenuScreenState createState() => FeedbackMenuScreenState();
}

class FeedbackMenuScreenState extends State<FeedbackMenuScreen> {
  late FlutterTts flutterTts;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    initTTS();
  }

  void initTTS() async {
    flutterTts = FlutterTts();

    try {
      // Basic settings
      await flutterTts.setVolume(1.0);
      await flutterTts.setSpeechRate(0.6);
      await flutterTts.setPitch(1.0);

      // Set handlers
      flutterTts.setStartHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = true;
          });
        }
      });

      flutterTts.setCompletionHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = false;
          });
        }
      });

      flutterTts.setErrorHandler((message) {
        if (mounted) {
          setState(() {
            isPlaying = false;
          });
        }
      });

      // Auto-play feedback menu message
      Future.delayed(Duration(milliseconds: 100), () {
        if (mounted) {
          speakFeedbackMenu();
        }
      });

    } catch (e) {
      if (kDebugMode) {
        print("TTS error: $e");
      }
    }
  }

  void speakFeedbackMenu() async {
    if (!isPlaying && mounted) {
      try {
        // Set language based on user's selection
        if (widget.languageCode == 'ms') {
          await flutterTts.setLanguage("ms-MY");
          await flutterTts.setVolume(1.0);
          await flutterTts.setSpeechRate(0.5);
          await flutterTts.setPitch(1.0);

          // First message: Language confirmation
          await flutterTts.speak("Anda telah memilih bahasa Melayu");

          if (kDebugMode) {
            print("Playing Malay language confirmation");
          }

          // Wait 2 seconds, then play instruction
          Future.delayed(Duration(milliseconds: 2500), () {
            if (mounted) {
              speakMalayInstruction();
            }
          });

        } else {
          // English version
          await flutterTts.setLanguage("en-US");
          await flutterTts.setVolume(1.0);
          await flutterTts.setSpeechRate(0.5);
          await flutterTts.setPitch(1.0);

          // First message: Language confirmation
          await flutterTts.speak("You have selected English language");

          if (kDebugMode) {
            print("Playing English language confirmation");
          }

          // Wait 2.5 seconds, then play instruction
          Future.delayed(Duration(milliseconds: 2500), () {
            if (mounted) {
              speakEnglishInstruction();
            }
          });
        }

      } catch (e) {
        if (kDebugMode) {
          print("Feedback menu auto-play failed: $e");
        }
      }
    }
  }

  void speakMalayInstruction() async {
    if (mounted) {
      try {
        await flutterTts.setLanguage("ms-MY");
        await flutterTts.setVolume(1.0);
        await flutterTts.setSpeechRate(0.5);
        await flutterTts.setPitch(1.0);
        await flutterTts.speak("Sila pilih Jenis Maklumbalas anda sama ada Maklumbalas pre program atau maklumbalas post-program");

        if (kDebugMode) {
          print("Playing Malay instruction message");
        }
      } catch (e) {
        if (kDebugMode) {
          print("Malay instruction failed: $e");
        }
      }
    }
  }

  void speakEnglishInstruction() async {
    if (mounted) {
      try {
        await flutterTts.setLanguage("en-US");
        await flutterTts.setVolume(1.0);
        await flutterTts.setSpeechRate(0.5);
        await flutterTts.setPitch(1.0);
        await flutterTts.speak("Please select your Feedback Type");

        if (kDebugMode) {
          print("Playing English instruction message");
        }
      } catch (e) {
        if (kDebugMode) {
          print("English instruction failed: $e");
        }
      }
    }
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 800;
    final logoWidth = isTablet ? 200.0 : 120.0;
    final logoHeight = isTablet ? 80.0 : 50.0;
    final welcomeBannerFontSize = isTablet ? 28.0 : 20.0;
    final sectionTitleFontSize = isTablet ? 24.0 : 18.0;
    final buttonHeight = isTablet ? 80.0 : 60.0;
    final buttonFontSize = isTablet ? 22.0 : 18.0;
    final horizontalPadding = isTablet ? 40.0 : 20.0;
    final iconSize = isTablet ? 40.0 : 32.0;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: isTablet ? 30 : 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: logoWidth,
                    height: logoHeight,
                    child: Image.asset(
                      'assets/suara_appbar.png',
                      width: logoWidth,
                      height: logoHeight,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Row(
                          children: [
                            Container(
                              width: logoHeight,
                              height: logoHeight,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.campaign,
                                color: Colors.black,
                                size: logoHeight * 0.6,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'SUARA',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isTablet ? 24 : 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.menu,
                      color: Colors.white,
                      size: isTablet ? 32 : 24,
                    ),
                  ),
                ],
              ),

              SizedBox(height: isTablet ? 40 : 30),

              // Welcome banner
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isTablet ? 24 : 20),
                decoration: BoxDecoration(
                  color: Color(0xFFFFD600),
                  borderRadius: BorderRadius.circular(isTablet ? 20 : 15),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFFFFD600).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  widget.languageCode == 'ms'
                      ? 'Selamat Datang ke Aplikasi SUARA'
                      : 'Welcome to SUARA Application',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: welcomeBannerFontSize,
                  ),
                ),
              ),

              SizedBox(height: isTablet ? 40 : 30),

              // Section title
              Text(
                widget.languageCode == 'ms' ? 'Jenis Maklumbalas' : 'Feedback Type',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: sectionTitleFontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: isTablet ? 24 : 20),

              // Pre-Program Button
              _buildFeedbackButton(
                context: context,
                title: 'Pre-Program',
                iconAsset: 'assets/pre_program_icon.png',
                buttonHeight: buttonHeight,
                buttonFontSize: buttonFontSize,
                iconSize: iconSize,
                onTap: () => _handleFeedbackType(context, 'pre-program'),
              ),

              SizedBox(height: isTablet ? 20 : 16),

              // Post-Program Button
              _buildFeedbackButton(
                context: context,
                title: 'Post-Program',
                iconAsset: 'assets/post_program_icon.png',
                buttonHeight: buttonHeight,
                buttonFontSize: buttonFontSize,
                iconSize: iconSize,
                onTap: () => _handleFeedbackType(context, 'post-program'),
              ),

              Spacer(),

              // Bottom info
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isTablet ? 20 : 16),
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey[700]!,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Color(0xFFFFD600),
                      size: isTablet ? 24 : 20,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.languageCode == 'ms'
                            ? 'Pilih jenis maklumbalas yang sesuai untuk program anda'
                            : 'Choose the appropriate feedback type for your program',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: isTablet ? 16 : 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: isTablet ? 30 : 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackButton({
    required BuildContext context,
    required String title,
    required String iconAsset,
    required double buttonHeight,
    required double buttonFontSize,
    required double iconSize,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: buttonHeight,
        decoration: BoxDecoration(
          color: Color(0xFFFFD600),
          borderRadius: BorderRadius.circular(buttonHeight / 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: iconSize + 16,
              height: iconSize + 16,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Image.asset(
                  iconAsset,
                  width: iconSize,
                  height: iconSize,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      title.contains('Pre') ? Icons.schedule : Icons.check_circle_outline,
                      color: Colors.black,
                      size: iconSize,
                    );
                  },
                ),
              ),
            ),
            SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: Colors.black,
                fontSize: buttonFontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleFeedbackType(BuildContext context, String type) {
    if (type == 'pre-program') {
      // Navigate to Pre-Program Personal Details Screen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PreProgramPersonalDetailsScreen(
            languageCode: widget.languageCode,
          ),
        ),
      );
    } else if (type == 'post-program') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.languageCode == 'ms'
                ? 'Anda telah memilih $type'
                : 'You have selected $type',
          ),
          backgroundColor: Color(0xFFFFD600),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}
class PreProgramPersonalDetailsScreen extends StatefulWidget {
  final String languageCode;

  const PreProgramPersonalDetailsScreen({super.key, required this.languageCode});

  @override
  PreProgramPersonalDetailsScreenState createState() => PreProgramPersonalDetailsScreenState();
}

class PreProgramPersonalDetailsScreenState extends State<PreProgramPersonalDetailsScreen> {
  late FlutterTts flutterTts;
  late FlutterSoundRecorder recorder;

  bool isPlaying = false;
  bool isRecording = false;
  String currentlyPlayingField = '';
  String currentRecordingField = '';

  // JSON data structure to capture form data
  Map<String, dynamic> personalDetailsData = {
    'programType': 'pre-program',
    'language': '',
    'timestamp': '',
    'personalDetails': {
      'nama': {'text': '', 'audioPath': ''},
      'umur': {'text': '', 'audioPath': ''},
      'pekerjaan': {'text': '', 'audioPath': ''},
      'bangsa': {'text': '', 'audioPath': ''},
    },
    'hasAttendedProgram': null,
  };

  // Text controllers for input fields
  final TextEditingController namaController = TextEditingController();
  final TextEditingController umurController = TextEditingController();
  final TextEditingController pekerjaanController = TextEditingController();
  final TextEditingController bangsaController = TextEditingController();

  get recordingDir => null;

  @override
  void initState() {
    super.initState();
    initializeData();
    initTTS();
    initRecorder();
    setupTextListeners();
  }

  void initializeData() {
    personalDetailsData['language'] = widget.languageCode;
    personalDetailsData['timestamp'] = DateTime.now().toIso8601String();

    if (kDebugMode) {
      print("Starting data capture: ${jsonEncode(personalDetailsData)}");
    }
  }

  void setupTextListeners() {
    namaController.addListener(() {
      personalDetailsData['personalDetails']['nama']['text'] = namaController.text;
      if (kDebugMode) {
        print("Nama updated: ${namaController.text}");
      }
    });

    umurController.addListener(() {
      personalDetailsData['personalDetails']['umur']['text'] = umurController.text;
      if (kDebugMode) {
        print("Umur updated: ${umurController.text}");
      }
    });

    pekerjaanController.addListener(() {
      personalDetailsData['personalDetails']['pekerjaan']['text'] = pekerjaanController.text;
      if (kDebugMode) {
        print("Pekerjaan updated: ${pekerjaanController.text}");
      }
    });

    bangsaController.addListener(() {
      personalDetailsData['personalDetails']['bangsa']['text'] = bangsaController.text;
      if (kDebugMode) {
        print("Bangsa updated: ${bangsaController.text}");
      }
    });
  }

  void initTTS() async {
    flutterTts = FlutterTts();

    try {
      await flutterTts.setVolume(1.0);
      await flutterTts.setSpeechRate(0.6);
      await flutterTts.setPitch(1.0);

      flutterTts.setStartHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = true;
          });
        }
      });

      flutterTts.setCompletionHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = false;
            currentlyPlayingField = '';
          });
        }
      });

      flutterTts.setErrorHandler((message) {
        if (mounted) {
          setState(() {
            isPlaying = false;
            currentlyPlayingField = '';
          });
        }
      });

      Future.delayed(Duration(milliseconds: 100), () {
        if (mounted) {
          speakWelcomeInstruction();
        }
      });

    } catch (e) {
      if (kDebugMode) {
        print("TTS error: $e");
      }
    }
  }

  void initRecorder() async {
    recorder = FlutterSoundRecorder();

    try {
      await recorder.openRecorder();
      if (kDebugMode) {
        print('Recorder initialized');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Recorder initialization error: $e');
      }
    }
  }

  void speakWelcomeInstruction() async {
    if (!isPlaying && mounted) {
      try {
        if (widget.languageCode == 'ms') {
          await flutterTts.setLanguage("ms-MY");
          await flutterTts.speak("Sila isikan butiran peribadi anda");
        } else {
          await flutterTts.setLanguage("en-US");
          await flutterTts.speak("Please fill in your personal details");
        }

        if (kDebugMode) {
          print("Playing welcome instruction");
        }
      } catch (e) {
        if (kDebugMode) {
          print("Welcome instruction failed: $e");
        }
      }
    }
  }

  void speakFieldLabel(String field) async {
    if (!isPlaying && mounted) {
      setState(() {
        currentlyPlayingField = field;
      });

      try {
        if (widget.languageCode == 'ms') {
          await flutterTts.setLanguage("ms-MY");
          String text = '';

          switch (field) {
            case 'nama':
              text = 'Sila masukkan nama anda';
              break;
            case 'umur':
              text = 'Sila masukkan umur anda';
              break;
            case 'pekerjaan':
              text = 'Sila masukkan pekerjaan anda';
              break;
            case 'bangsa':
              text = 'Sila masukkan bangsa anda';
              break;
          }

          await flutterTts.speak(text);
        } else {
          await flutterTts.setLanguage("en-US");
          String text = '';

          switch (field) {
            case 'nama':
              text = 'Please enter your name';
              break;
            case 'umur':
              text = 'Please enter your age';
              break;
            case 'pekerjaan':
              text = 'Please enter your occupation';
              break;
            case 'bangsa':
              text = 'Please enter your race';
              break;
          }

          await flutterTts.speak(text);
        }

        if (kDebugMode) {
          print("Playing field instruction for: $field");
        }
      } catch (e) {
        if (kDebugMode) {
          print("Field instruction failed: $e");
        }
      }
    }
  }

  void startRecording(String field) async {
    if (!isRecording && mounted) {
      try {
        setState(() {
          isRecording = true;
          currentRecordingField = field;
        });
        
        String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
        String filePath = '$recordingDir/${field}_$timestamp.aac';

        await recorder.startRecorder(
          toFile: filePath,
          codec: Codec.aacADTS,
        );

        if (kDebugMode) {
          print("Started recording for field: $field, path: $filePath");
        }
      } catch (e) {
        setState(() {
          isRecording = false;
          currentRecordingField = '';
        });
        if (kDebugMode) {
          print("Start recording error: $e");
        }
        _showErrorDialog('Recording failed: ${e.toString()}');
      }
    }
  }

  void stopRecording() async {
    if (isRecording) {
      try {
        String? filePath = await recorder.stopRecorder();

        if (filePath != null && currentRecordingField.isNotEmpty) {
          // Save the audio path to the data structure
          personalDetailsData['personalDetails'][currentRecordingField]['audioPath'] =
              filePath;

          if (kDebugMode) {
            print("Recording saved for $currentRecordingField: $filePath");
          }

          // Show confirmation to user
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  widget.languageCode == 'ms'
                      ? 'Rakaman audio disimpan untuk $currentRecordingField'
                      : 'Audio recording saved for $currentRecordingField',
                ),
                backgroundColor: Color(0xFFFFD600),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }

        setState(() {
          isRecording = false;
          currentRecordingField = '';
        });

        if (kDebugMode) {
          print("Stopped recording");
        }
      } catch (e) {
        setState(() {
          isRecording = false;
          currentRecordingField = '';
        });
        if (kDebugMode) {
          print("Stop recording error: $e");
        }
        _showErrorDialog('Failed to stop recording');
      }
    }
  }

  void _showErrorDialog(String message) {
    if (mounted) {
      showDialog(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: Text(widget.languageCode == 'ms' ? 'Ralat' : 'Error'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  void _handleMicTap(String field) {
    // Stop any ongoing TTS first
    if (isPlaying) {
      flutterTts.stop();
    }

    // Use voice recording
    if (isRecording && currentRecordingField == field) {
      stopRecording();
    } else {
      startRecording(field);
    }
  }

  void updateProgramAttendance(bool hasAttended) {
    setState(() {
      personalDetailsData['hasAttendedProgram'] = hasAttended;
    });

    if (kDebugMode) {
      print("Program attendance updated: $hasAttended");
      print("Final JSON: ${jsonEncode(personalDetailsData)}");
    }
  }

  @override
  void dispose() {
    flutterTts.stop();
    recorder.closeRecorder();
    namaController.dispose();
    umurController.dispose();
    pekerjaanController.dispose();
    bangsaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 800;
    final horizontalPadding = isTablet ? 40.0 : 20.0;
    final fieldHeight = isTablet ? 60.0 : 50.0;
    final labelFontSize = isTablet ? 18.0 : 16.0;
    final inputFontSize = isTablet ? 16.0 : 14.0;

    return Scaffold(
      backgroundColor: Color(0xFF2E4F3E),
      appBar: AppBar(
        backgroundColor: Color(0xFF2E4F3E),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Icon(Icons.campaign, color: Colors.white, size: 24),
            SizedBox(width: 8),
            Text(
              'SUARA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.menu, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header banner
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isTablet ? 20 : 16),
                decoration: BoxDecoration(
                  color: Color(0xFFFFD600),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.languageCode == 'ms'
                      ? 'Pre-Program: Butiran Peribadi'
                      : 'Pre-Program: Personal Details',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: isTablet ? 22 : 18,
                  ),
                ),
              ),

              SizedBox(height: isTablet ? 24 : 20),

              // Voice indicator
              if (isPlaying || isRecording)
                Container(
                  margin: EdgeInsets.only(bottom: 16),
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Color(0xFFFFD600).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Color(0xFFFFD600).withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isRecording ? Icons.fiber_manual_record : Icons.volume_up,
                        color: Color(0xFFFFD600),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _getStatusText(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Input fields
              _buildInputField(
                field: 'nama',
                label: widget.languageCode == 'ms' ? 'Nama' : 'Name',
                controller: namaController,
                fieldHeight: fieldHeight,
                labelFontSize: labelFontSize,
                inputFontSize: inputFontSize,
              ),

              SizedBox(height: isTablet ? 20 : 16),

              _buildInputField(
                field: 'umur',
                label: widget.languageCode == 'ms' ? 'Umur' : 'Age',
                controller: umurController,
                fieldHeight: fieldHeight,
                labelFontSize: labelFontSize,
                inputFontSize: inputFontSize,
                keyboardType: TextInputType.number,
              ),

              SizedBox(height: isTablet ? 20 : 16),

              _buildInputField(
                field: 'pekerjaan',
                label: widget.languageCode == 'ms' ? 'Pekerjaan' : 'Occupation',
                controller: pekerjaanController,
                fieldHeight: fieldHeight,
                labelFontSize: labelFontSize,
                inputFontSize: inputFontSize,
              ),

              SizedBox(height: isTablet ? 20 : 16),

              _buildInputField(
                field: 'bangsa',
                label: widget.languageCode == 'ms' ? 'Bangsa' : 'Race',
                controller: bangsaController,
                fieldHeight: fieldHeight,
                labelFontSize: labelFontSize,
                inputFontSize: inputFontSize,
              ),

              SizedBox(height: isTablet ? 30 : 24),

              // Program attendance question
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isTablet ? 20 : 16),
                decoration: BoxDecoration(
                  color: Color(0xFFFFD600),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.languageCode == 'ms'
                          ? 'Adakah anda pernah menyertai program ini?'
                          : 'Have you ever attended this program?',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                        fontSize: labelFontSize,
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => updateProgramAttendance(true),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: personalDetailsData['hasAttendedProgram'] == true
                                    ? Colors.green
                                    : Colors.green.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                  color: Colors.green,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    widget.languageCode == 'ms' ? 'Ya' : 'Yes',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: inputFontSize,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => updateProgramAttendance(false),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: personalDetailsData['hasAttendedProgram'] == false
                                    ? Colors.red
                                    : Colors.red.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                  color: Colors.red,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.cancel,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    widget.languageCode == 'ms' ? 'Tidak' : 'No',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: inputFontSize,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: isTablet ? 30 : 24),

              // Continue button
              GestureDetector(
                onTap: () {
                  if (kDebugMode) {
                    print("Navigating to feedback questions with data: ${jsonEncode(personalDetailsData)}");
                  }
                  Navigator.push(
                  context,
                    MaterialPageRoute(
                      builder: (context) => PreProgramFeedbackScreen(
                       languageCode: widget.languageCode,
                      personalDetailsData: personalDetailsData,
                    ),
    )
                  );
  },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: isTablet ? 16 : 14),
                  decoration: BoxDecoration(
                    color: Color(0xFFFFD600),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.languageCode == 'ms' ? 'Seterusnya' : 'Continue',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: isTablet ? 18 : 16,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward,
                        color: Colors.black,
                        size: isTablet ? 24 : 20,
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: isTablet ? 20 : 16),
            ],
          ),
        ),
      ),
    );
  }

  String _getStatusText() {
    if (isPlaying) {
      return currentlyPlayingField.isEmpty
          ? (widget.languageCode == 'ms' ? 'Memainkan arahan...' : 'Playing instruction...')
          : (widget.languageCode == 'ms'
          ? 'Memainkan arahan untuk $currentlyPlayingField...'
          : 'Playing instruction for $currentlyPlayingField...');
    } else if (isRecording) {
      return widget.languageCode == 'ms'
          ? 'Merakam audio untuk $currentRecordingField...'
          : 'Recording audio for $currentRecordingField...';
    }
    return '';
  }

  Widget _buildInputField({
    required String field,
    required String label,
    required TextEditingController controller,
    required double fieldHeight,
    required double labelFontSize,
    required double inputFontSize,
    TextInputType? keyboardType,
  }) {
    bool isCurrentlyRecording = isRecording && currentRecordingField == field;
    bool hasAudioRecording = personalDetailsData['personalDetails'][field]['audioPath']?.isNotEmpty ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label with speaker button
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Color(0xFFFFD600),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: labelFontSize,
                ),
              ),
              SizedBox(width: 8),
              GestureDetector(
                onTap: () => speakFieldLabel(field),
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.volume_up,
                    color: Colors.black,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 8),

        // Input field with mic button
        Container(
          height: fieldHeight,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  style: TextStyle(
                    fontSize: inputFontSize,
                    color: Colors.black,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    hintText: widget.languageCode == 'ms'
                        ? 'Masukkan $label'
                        : 'Enter $label',
                    hintStyle: TextStyle(
                      color: Colors.grey[500],
                      fontSize: inputFontSize,
                    ),
                  ),
                ),
              ),
              // Microphone button
              GestureDetector(
                onTap: () => _handleMicTap(field),
                child: Container(
                  margin: EdgeInsets.only(right: 8),
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isCurrentlyRecording
                        ? Colors.red.withValues(alpha: 0.2)
                        : (hasAudioRecording
                        ? Colors.green.withValues(alpha: 0.2)
                        : Colors.grey.withValues(alpha: 0.1)),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isCurrentlyRecording
                          ? Colors.red
                          : (hasAudioRecording
                          ? Colors.green
                          : Colors.grey),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    isCurrentlyRecording
                        ? Icons.stop
                        : Icons.fiber_manual_record,
                    color: isCurrentlyRecording
                        ? Colors.red
                        : (hasAudioRecording
                        ? Colors.green
                        : Colors.grey[600]),
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Audio recording indicator
        if (hasAudioRecording)
          Padding(
            padding: EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Icon(
                  Icons.audiotrack,
                  color: Colors.green,
                  size: 14,
                ),
                SizedBox(width: 4),
                Text(
                  widget.languageCode == 'ms'
                      ? 'Audio dirakam'
                      : 'Audio recorded',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
class PreProgramFeedbackScreen extends StatefulWidget {
  final String languageCode;
  final Map<String, dynamic> personalDetailsData;

  const PreProgramFeedbackScreen({
    super.key,
    required this.languageCode,
    required this.personalDetailsData,
  });

  @override
  PreProgramFeedbackScreenState createState() => PreProgramFeedbackScreenState();
}

class PreProgramFeedbackScreenState extends State<PreProgramFeedbackScreen> {
  late FlutterTts flutterTts;
  bool isPlaying = false;
  String currentlyPlayingQuestion = '';

  // Feedback ratings (1-5, where 1=very sad, 5=very happy)
  Map<String, int?> feedbackRatings = {
    'question1': null,
    'question2': null,
    'question3': null,
    'question4': null,
  };

  // Questions in both languages
  final Map<String, Map<String, String>> questions = {
    'question1': {
      'ms': 'Saya belum mempunyai pengetahuan yang mendalam tentang topik program ini.',
      'en': 'I do not have deep knowledge about this program topic.',
    },
    'question2': {
      'ms': 'Pengetahuan saya masih terhad untuk diamalkan dalam kehidupan seharian.',
      'en': 'My knowledge is still limited to apply in daily life.',
    },
    'question3': {
      'ms': 'Saya belum pasti sama ada pengetahuan ini sesuai untuk ahli keluarga saya.',
      'en': 'I am not sure if this knowledge is suitable for my family members.',
    },
    'question4': {
      'ms': 'Saya tidak pasti sama ada ilmu ini boleh memberi manfaat kepada komuniti saya.',
      'en': 'I am not sure if this knowledge can benefit my community.',
    },
  };

  @override
  void initState() {
    super.initState();
    initTTS();
  }

  void initTTS() async {
    flutterTts = FlutterTts();

    try {
      await flutterTts.setVolume(1.0);
      await flutterTts.setSpeechRate(0.6);
      await flutterTts.setPitch(1.0);

      flutterTts.setStartHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = true;
          });
        }
      });

      flutterTts.setCompletionHandler(() {
        if (mounted) {
          setState(() {
            isPlaying = false;
            currentlyPlayingQuestion = '';
          });
        }
      });

      flutterTts.setErrorHandler((message) {
        if (mounted) {
          setState(() {
            isPlaying = false;
            currentlyPlayingQuestion = '';
          });
        }
      });

      // Auto-play welcome instruction
      Future.delayed(Duration(milliseconds: 500), () {
        if (mounted) {
          speakWelcomeInstruction();
        }
      });

    } catch (e) {
      if (kDebugMode) {
        print("TTS error: $e");
      }
    }
  }

  void speakWelcomeInstruction() async {
    if (!isPlaying && mounted) {
      try {
        if (widget.languageCode == 'ms') {
          await flutterTts.setLanguage("ms-MY");
          await flutterTts.speak("Sila berikan maklumbalas anda untuk setiap soalan dengan memilih emoji yang sesuai");
        } else {
          await flutterTts.setLanguage("en-US");
          await flutterTts.speak("Please provide your feedback for each question by selecting the appropriate emoji");
        }

        if (kDebugMode) {
          print("Playing welcome instruction");
        }
      } catch (e) {
        if (kDebugMode) {
          print("Welcome instruction failed: $e");
        }
      }
    }
  }

  void speakQuestion(String questionKey) async {
    if (!isPlaying && mounted) {
      setState(() {
        currentlyPlayingQuestion = questionKey;
      });

      try {
        if (widget.languageCode == 'ms') {
          await flutterTts.setLanguage("ms-MY");
        } else {
          await flutterTts.setLanguage("en-US");
        }

        String questionText = questions[questionKey]![widget.languageCode]!;
        await flutterTts.speak(questionText);

        if (kDebugMode) {
          print("Playing question: $questionKey");
        }
      } catch (e) {
        if (kDebugMode) {
          print("Question TTS failed: $e");
        }
      }
    }
  }

  void updateRating(String questionKey, int rating) {
    setState(() {
      feedbackRatings[questionKey] = rating;
    });

    if (kDebugMode) {
      print("Updated rating for $questionKey: $rating");
    }
  }

  Future<void> saveDataToFile() async {
    try {
      // Combine personal details with feedback ratings
      Map<String, dynamic> completeData = Map.from(widget.personalDetailsData);
      completeData['feedbackRatings'] = feedbackRatings;
      completeData['completedAt'] = DateTime.now().toIso8601String();

      if (kDebugMode) {
        print("Complete data to save: ${jsonEncode(completeData)}");
      }

      // Get app documents directory
      Directory appDocDir = await getApplicationDocumentsDirectory();
      String dataDir = '${appDocDir.path}/feedback_data';
      await Directory(dataDir).create(recursive: true);

      // Create filename with timestamp
      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String fileName = 'preprogram_feedback_$timestamp.json';
      String filePath = '$dataDir/$fileName';

      // Write JSON data to file
      File file = File(filePath);
      await file.writeAsString(jsonEncode(completeData));

      if (kDebugMode) {
        print("Data saved to: $filePath");
      }

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.languageCode == 'ms'
                  ? 'Data berjaya disimpan!'
                  : 'Data saved successfully!',
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }

    } catch (e) {
      if (kDebugMode) {
        print("Save data error: $e");
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.languageCode == 'ms'
                  ? 'Ralat menyimpan data: $e'
                  : 'Error saving data: $e',
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  bool get canSaveData {
    return feedbackRatings.values.every((rating) => rating != null);
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 800;
    final horizontalPadding = isTablet ? 40.0 : 20.0;
    final questionFontSize = isTablet ? 18.0 : 16.0;
    final emojiSize = isTablet ? 50.0 : 45.0;

    return Scaffold(
      backgroundColor: Color(0xFF2E4F3E),
      appBar: AppBar(
        backgroundColor: Color(0xFF2E4F3E),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Icon(Icons.campaign, color: Colors.white, size: 24),
            SizedBox(width: 8),
            Text(
              'SUARA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.menu, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header banner
            Container(
              width: double.infinity,
              margin: EdgeInsets.all(horizontalPadding),
              padding: EdgeInsets.all(isTablet ? 20 : 16),
              decoration: BoxDecoration(
                color: Color(0xFFFFD600),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.languageCode == 'ms'
                    ? 'Pre-Program: Maklumbalas'
                    : 'Pre-Program: Feedback',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: isTablet ? 22 : 18,
                ),
              ),
            ),

            // Section title
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.languageCode == 'ms'
                      ? 'Pengetahuan & Kesedaran'
                      : 'Knowledge & Awareness',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 20 : 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SizedBox(height: 16),

            // Questions list
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  String questionKey = questions.keys.elementAt(index);
                  String questionText = questions[questionKey]![widget.languageCode]!;
                  int questionNumber = index + 1;

                  return Container(
                    margin: EdgeInsets.only(bottom: 24),
                    padding: EdgeInsets.all(isTablet ? 20 : 16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Question text with TTS button
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                '$questionNumber. $questionText',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: questionFontSize,
                                  fontWeight: FontWeight.w500,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            GestureDetector(
                              onTap: () => speakQuestion(questionKey),
                              child: Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: (isPlaying && currentlyPlayingQuestion == questionKey)
                                      ? Color(0xFFFFD600).withValues(alpha: 0.3)
                                      : Color(0xFFFFD600).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Color(0xFFFFD600).withValues(alpha: 0.5),
                                    width: 1,
                                  ),
                                ),
                                child: Icon(
                                  Icons.volume_up,
                                  color: Color(0xFFFFD600),
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 16),

                        // Emoji rating
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(5, (emojiIndex) {
                            int rating = emojiIndex + 1;
                            bool isSelected = feedbackRatings[questionKey] == rating;
                            bool isDimmed = feedbackRatings[questionKey] != null && !isSelected;

                            return GestureDetector(
                              onTap: () => updateRating(questionKey, rating),
                              child: Container(
                                width: emojiSize,
                                height: emojiSize,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Color(0xFFFFD600).withValues(alpha: 0.3)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(emojiSize / 2),
                                  border: isSelected
                                      ? Border.all(
                                    color: Color(0xFFFFD600),
                                    width: 2,
                                  )
                                      : null,
                                ),
                                child: Center(
                                  child: Opacity(
                                    opacity: isDimmed ? 0.3 : 1.0,
                                    child: Text(
                                      _getEmojiForRating(rating),
                                      style: TextStyle(
                                        fontSize: isTablet ? 28 : 24,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Save button
            Padding(
              padding: EdgeInsets.all(horizontalPadding),
              child: GestureDetector(
                onTap: canSaveData ? () => saveDataToFile() : null,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: isTablet ? 16 : 14),
                  decoration: BoxDecoration(
                    color: canSaveData
                        ? Color(0xFFFFD600)
                        : Colors.grey.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: canSaveData
                        ? [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ]
                        : null,
                  ),
                  child: Text(
                    widget.languageCode == 'ms' ? 'Simpan Data' : 'Save Data',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: canSaveData ? Colors.black : Colors.grey[600],
                      fontWeight: FontWeight.w600,
                      fontSize: isTablet ? 18 : 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getEmojiForRating(int rating) {
    switch (rating) {
      case 1:
        return '😡'; // Very sad/angry - strongly disagree
      case 2:
        return '😞'; // Sad - disagree
      case 3:
        return '😐'; // Neutral
      case 4:
        return '😊'; // Happy - agree
      case 5:
        return '😍'; // Very happy - strongly agree
      default:
        return '😐';
    }
  }
}
