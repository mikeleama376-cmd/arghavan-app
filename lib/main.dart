import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

// اگر کلید Gemini API دارید اینجا قرار دهید تا داستان‌های کاملاً زنده تولید شود
const String GEMINI_API_KEY = 'AQ.Ab8RN6JqO7OieG8fDw8-wduJmAdAXIza4cQ8IhkvRGFjKfp3Ew';

void main() {
  runApp(const ArghavanApp());
}

class ArghavanApp extends StatelessWidget {
  const ArghavanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دنیای جادویی ارغوان',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C3AED),
          primary: const Color(0xFF7C3AED),
          secondary: const Color(0xFFEC4899),
        ),
        textTheme: GoogleFonts.vazirmatnTextTheme(),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainShell(),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0; // 0: خانه, 1: داستان, 2: بازی, 3: کارتون
  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _lastWords = '';
  String _pendingStoryTopic = '';

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('fa-IR');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.05);
    // خوش‌آمدگویی صوتی هنگام باز شدن اپلیکیشن
    await _tts.speak(
      'سلام ارغوان خوش اومدی! دوست داری بازی کنیم یا کارتون ببینی یا داستان برات بخونم؟',
    );
  }

  String _normalize(String text) {
    return text
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll(RegExp(r'[\s\u200c]+'), '')
        .toLowerCase();
  }

  Future<void> _toggleVoiceCommand() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    bool available = await _speech.initialize();
    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('میکروفون روی این گوشی در دسترس نیست.')),
        );
      }
      return;
    }

    setState(() => _isListening = true);
    _speech.listen(
      localeId: 'fa_IR',
      onResult: (result) {
        setState(() {
          _lastWords = result.recognizedWords;
        });
        if (result.finalResult) {
          setState(() => _isListening = false);
          _handleVoiceRouting(_lastWords);
        }
      },
    );
  }

  void _handleVoiceRouting(String spokenText) {
    final norm = _normalize(spokenText);
    if (norm.contains('داستان') ||
        norm.contains('قصه') ||
        norm.contains('پپا') ||
        norm.contains('پینوکیو') ||
        norm.contains('بینگ') ||
        norm.contains('باباسفنج')) {
      setState(() {
        _pendingStoryTopic = spokenText;
        _selectedIndex = 1;
      });
    } else if (norm.contains('بازی') || norm.contains('معما')) {
      setState(() => _selectedIndex = 2);
    } else if (norm.contains('کارتون') ||
        norm.contains('فیلم') ||
        norm.contains('یوتیوب')) {
      setState(() => _selectedIndex = 3);
    } else if (norm.contains('خانه')) {
      setState(() => _selectedIndex = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeView(onNavigate: (i) => setState(() => _selectedIndex = i)),
      StoryView(
        tts: _tts,
        initialTopic: _pendingStoryTopic,
        onTopicConsumed: () => _pendingStoryTopic = '',
      ),
      const GamesView(),
      const CinemaView(),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E8FF), Color(0xFFFCE7F3), Color(0xFFFEF9C3)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                            ),
                          ),
                          child: const Center(
                            child: Text('👧🏻', style: TextStyle(fontSize: 22)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'دنیای جادویی ارغوان',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4C1D95),
                              ),
                            ),
                            Text(
                              'دوست هوشمند و قصه‌گوی تو ✨',
                              style: TextStyle(fontSize: 11, color: Colors.black54),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => setState(() => _selectedIndex = 0),
                      icon: const Icon(Icons.home_rounded, color: Color(0xFF4C1D95)),
                    ),
                  ],
                ),
              ),
              Expanded(child: pages[_selectedIndex]),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.large(
        onPressed: _toggleVoiceCommand,
        backgroundColor: _isListening ? Colors.redAccent : const Color(0xFF7C3AED),
        child: Icon(
          _isListening ? Icons.mic : Icons.mic_none_rounded,
          color: Colors.white,
          size: 36,
        ),
      ),
    );
  }
}

// -------------------- 1. Home View --------------------
class HomeView extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const HomeView({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        const Text(
          'سلام ارغوان قشنگم! 💜',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Color(0xFF4C1D95),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'امروز دوست داری با هم بازی کنیم، کارتون ببینیم یا داستان بخونیم؟',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: Colors.black87),
        ),
        const SizedBox(height: 24),
        _MenuCard(
          emoji: '📖',
          title: 'داستان جادویی',
          subtitle: 'بگو چه داستانی دوست داری تا برات بسازم و بخونم!',
          onTap: () => onNavigate(1),
        ),
        const SizedBox(height: 14),
        _MenuCard(
          emoji: '🎮',
          title: 'بازی‌های فکری',
          subtitle: 'معما، رنگ‌ها و حدس زدن شخصیت‌های کارتونی',
          onTap: () => onNavigate(2),
        ),
        const SizedBox(height: 14),
        _MenuCard(
          emoji: '📺',
          title: 'سینمای کارتون',
          subtitle: 'تماشای پپاپیگ، پینوکیو، باب‌اسفنجی و بینگ در یوتیوب',
          onTap: () => onNavigate(3),
        ),
      ],
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.92),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C3AED).withOpacity(0.1),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF4C1D95),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black54)),
                ],
              ),
            ),
            const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Color(0xFF7C3AED)),
          ],
        ),
      ),
    );
  }
}

// -------------------- 2. Story View (AI + Offline + Native TTS) --------------------
class StoryLine {
  final String speaker;
  final String text;
  StoryLine(this.speaker, this.text);
}

class StoryView extends StatefulWidget {
  final FlutterTts tts;
  final String initialTopic;
  final VoidCallback onTopicConsumed;

  const StoryView({
    super.key,
    required this.tts,
    required this.initialTopic,
    required this.onTopicConsumed,
  });

  @override
  State<StoryView> createState() => _StoryViewState();
}

class _StoryViewState extends State<StoryView> {
  final TextEditingController _controller = TextEditingController();
  bool _loading = false;
  int _speakingIndex = -1;
  String _storyTitle = '';
  List<StoryLine> _lines = [];

  @override
  void didUpdateWidget(covariant StoryView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTopic.isNotEmpty) {
      _controller.text = widget.initialTopic;
      widget.onTopicConsumed();
      _generateStory();
    }
  }

  String _normalize(String s) =>
      s.replaceAll('ي', 'ی').replaceAll('ك', 'ک').replaceAll(RegExp(r'[\s\u200c]+'), '');

  Future<void> _generateStory() async {
    final topic = _controller.text.trim();
    if (topic.isEmpty) return;

    await widget.tts.stop();
    setState(() {
      _loading = true;
      _speakingIndex = -1;
    });

    // اگر کلید API ست شده باشد از Gemini داستان زنده می‌گیرد
    if (GEMINI_API_KEY.isNotEmpty) {
      try {
        final url = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$GEMINI_API_KEY',
        );
        final prompt =
            'یک داستان کودکانه بلند، جذاب و دیالوگ‌محور برای دختری به نام ارغوان با موضوع "$topic" بنویس. خروجی را فقط به صورت خطوطی با فرمت "نام شخصیت: متن دیالوگ" برگردان.';
        final res = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt}
                ]
              }
            ]
          }),
        );
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          final text =
              data['candidates'][0]['content']['parts'][0]['text'] as String;
          final parsed = text
              .split('\n')
              .where((line) => line.contains(':'))
              .map((line) {
                final parts = line.split(':');
                return StoryLine(parts[0].trim(), parts.sublist(1).join(':').trim());
              })
              .toList();
          if (parsed.isNotEmpty) {
            setState(() {
              _storyTitle = topic;
              _lines = parsed;
              _loading = false;
            });
            _playAllLines();
            return;
          }
        }
      } catch (_) {}
    }

    // داستان‌های بلند و دیالوگ‌محور آفلاین (هوشمند نسبت به فاصله‌ها)
    final norm = _normalize(topic);
    if (norm.contains('پپا') || norm.contains('فرودگاه')) {
      _storyTitle = '🐷 ماجرای پپاپیگ و چمدان جادویی در فرودگاه';
      _lines = [
        StoryLine('راوی', 'یک روز آفتابی و قشنگ، ارغوان با لباس بنفش دوست‌داشتنی‌اش همراه پپاپیگ و جورج به فرودگاه بزرگ رفتند.'),
        StoryLine('پپاپیگ', 'وای ارغوان! نگاه کن هواپیماها چقدر بزرگ هستن! انگار دارن با ابرها مسابقه می‌دن!'),
        StoryLine('ارغوان', 'آره پپا! اما صبر کن... چمدان قرمز من کو؟ الان قراره سوار هواپیما بشیم!'),
        StoryLine('راوی', 'همه‌جا رو گشتند تا اینکه پپاپیگ پشت میز بازرسی یه چمدان دید که روش یه برچسب ستاره بنفش داشت.'),
        StoryLine('پپاپیگ', 'پیداش کردم! خودشه! وای چه خوب که حواسمون جمع بود و با هم پیداش کردیم.'),
      ];
    } else if (norm.contains('پینوکیو') || norm.contains('بینگ') || norm.contains('مدرسه')) {
      _storyTitle = '🪵 پینوکیو و بینگ در کلاس نقاشی مدرسه';
      _lines = [
        StoryLine('راوی', 'صبح زود صدای زنگ مدرسه پیچید. ارغوان، پینوکیو و بینگ با کوله‌پشتی‌های رنگی وارد حیاط شدند.'),
        StoryLine('بینگ', 'وای ارغوان! امروز خانم معلم گفته قراره یه نقاشی بزرگ بکشیم. مداد بنفش من کجاست؟'),
        StoryLine('پینوکیو', 'بچه‌ها، اگه نقاشیم قشنگ نشه دماغم دراز نمی‌شه؟ یکم می‌ترسم!'),
        StoryLine('ارغوان', 'نه پینوکیو! فقط وقتی دروغ بگی دماغت دراز می‌شه. بیا من بهت یاد بدم چطوری یه ستاره قشنگ بکشی.'),
        StoryLine('راوی', 'در پایان روز، نقاشی بچه‌ها بهترین نقاشی مدرسه شد و خانم معلم روی هر سه تای اون‌ها ستاره تشویق زد.'),
      ];
    } else {
      _storyTitle = '💜 ارغوان و سرزمین ابرهای بنفش';
      _lines = [
        StoryLine('راوی', 'شبی از شب‌ها، ارغوان در حالی که لباس بنفش قشنگش رو پوشیده بود، سوار یک بادکنک جادویی شد.'),
        StoryLine('ارغوان', 'وای چه بالا اومدم! تمام ابرها رنگ بنفش و صورتی هستن!'),
        StoryLine('پینوکیو', 'سلام ارغوان! به سرزمین قصه‌ها خوش اومدی. اینجا هر آرزویی که با مهربونی بکنی واقعی می‌شه.'),
        StoryLine('پپاپیگ', 'ما برات یک جشن بزرگ گرفتیم! بیا همگی با هم بخندیم و بازی کنیم!'),
      ];
    }

    setState(() => _loading = false);
    _playAllLines();
  }

  Future<void> _playAllLines() async {
    for (int i = 0; i < _lines.length; i++) {
      if (!mounted) return;
      final line = _lines[i];
      setState(() => _speakingIndex = i);

      // تغییر لحن بر اساس شخصیت
      double pitch = 1.0;
      if (line.speaker.contains('پپا')) pitch = 1.35;
      if (line.speaker.contains('بینگ')) pitch = 1.25;
      if (line.speaker.contains('ارغوان')) pitch = 1.15;

      await widget.tts.setPitch(pitch);
      await widget.tts.awaitSpeakCompletion(true);
      await widget.tts.speak('${line.speaker} می‌گوید: ${line.text}');
    }
    if (mounted) setState(() => _speakingIndex = -1);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: 'مثلاً: پپاپیگ در فرودگاه...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            suffixIcon: IconButton(
              icon: const Icon(Icons.auto_awesome, color: Color(0xFF7C3AED)),
              onPressed: _generateStory,
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_lines.isNotEmpty) ...[
          Text(
            _storyTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF4C1D95),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _playAllLines,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('پخش صوتی'),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  await widget.tts.stop();
                  setState(() => _speakingIndex = -1);
                },
                icon: const Icon(Icons.stop_rounded),
                label: const Text('توقف'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._lines.asMap().entries.map((entry) {
            final idx = entry.key;
            final line = entry.value;
            final active = idx == _speakingIndex;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: active ? const Color(0xFFEDE9FE) : Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(16),
                border: Border(
                  right: BorderSide(
                    color: active ? const Color(0xFFEC4899) : const Color(0xFF7C3AED),
                    width: 5,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${line.speaker}:',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF4C1D95),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(line.text, style: const TextStyle(fontSize: 15, height: 1.7)),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}

// -------------------- 3. Games View --------------------
class GamesView extends StatefulWidget {
  const GamesView({super.key});

  @override
  State<GamesView> createState() => _GamesViewState();
}

class _GamesViewState extends State<GamesView> {
  String _feedback = 'یکی از جواب‌ها رو انتخاب کن!';

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        const Text(
          '🎮 معمای امروز ارغوان',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF4C1D95)),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              const Text(
                'کدام شخصیت اگر دروغ بگوید دماغش دراز می‌شود؟',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ElevatedButton(
                    onPressed: () => setState(() => _feedback = 'آفرین ارغوان باهوش! پینوکیو درسته! 🎉💜'),
                    child: const Text('🪵 پینوکیو'),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => _feedback = 'نه عزیزم! دوباره فکر کن!'),
                    child: const Text('🐷 پپاپیگ'),
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => _feedback = 'نه عزیزم! دوباره فکر کن!'),
                    child: const Text('🧽 باب‌اسفنجی'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _feedback,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// -------------------- 4. Cinema View (In-App YouTube) --------------------
class CinemaView extends StatefulWidget {
  const CinemaView({super.key});

  @override
  State<CinemaView> createState() => _CinemaViewState();
}

class _CinemaViewState extends State<CinemaView> {
  late YoutubePlayerController _ytController;

  @override
  void initState() {
    super.initState();
    _ytController = YoutubePlayerController(
      initialVideoId: 'zO5w4c0sY9E',
      flags: const YoutubePlayerFlags(autoPlay: false),
    );
  }

  @override
  void dispose() {
    _ytController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        const Text(
          '🎬 سینمای کارتون ارغوان',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF4C1D95)),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            ActionChip(
              label: const Text('🪵 پینوکیو'),
              onPressed: () => _ytController.load('zO5w4c0sY9E'),
            ),
            ActionChip(
              label: const Text('🧽 باب‌اسفنجی'),
              onPressed: () => _ytController.load('r9LelXa3U_I'),
            ),
            ActionChip(
              label: const Text('🐰 بینگ'),
              onPressed: () => _ytController.load('8m5L3L1y5K8'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: YoutubePlayer(
            controller: _ytController,
            showVideoProgressIndicator: true,
          ),
        ),
      ],
    );
  }
}
