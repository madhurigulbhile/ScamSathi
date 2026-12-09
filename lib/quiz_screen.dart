import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color _purple = Color(0xFF5B2FD6);
const Color _dark = Color(0xFF1E0A4D);
const Color _body = Color(0xFF3B2A6B);

const String _seenKey = 'quiz_seen_ids';
const int _quizLength = 10;

// ---------------- QUESTION BANK ----------------
// options[0] is ALWAYS the correct answer here.
// Options are shuffled at runtime, so the position of the right
// answer changes every time.

class _Q {
  final int id; // must be unique
  final String question;
  final List<String> options; // first one = correct
  final String explanation;

  const _Q(this.id, this.question, this.options, this.explanation);
}

const List<_Q> _bank = [
  _Q(1, 'Someone asks for your bank OTP. What should you do?',
      ['Never share it', 'Share it', 'Post it online', 'Send half of it'],
      'Keep OTPs private. Banks never ask for them.'),
  _Q(2, 'You receive a suspicious bank link. What is safest?',
      ['Use the official bank app', 'Open it immediately', 'Enter your PIN', 'Forward it to everyone'],
      'Always use the official app or website.'),
  _Q(3, 'A job offer requires an upfront fee. What might it be?',
      ['A possible scam', 'A guarantee', 'A bank service', 'A reward'],
      'Upfront job fees are a big warning sign.'),
  _Q(4, 'How should you manage passwords?',
      ['Keep them private and strong', 'Share them', 'Reuse everywhere', 'Post them online'],
      'Use strong, unique passwords for each account.'),
  _Q(5, 'Someone asks you to scan a QR code to receive money.',
      ['Verify the request', 'Scan without checking', 'Enter your UPI PIN', 'Share your OTP'],
      'You never need a PIN to receive money. A UPI PIN only authorises payments.'),
  _Q(6, 'A URL is not found in a threat database. What does it mean?',
      ['Not found in that database', 'Guaranteed safe', 'Cannot be hacked', 'Always trustworthy'],
      'New or unreported malicious URLs may be missing.'),
  _Q(7, 'A caller demands instant payment and threatens you.',
      ['Verify independently', 'Pay immediately', 'Share bank details', 'Give them your OTP'],
      'Scammers create panic. Stop and verify on your own.'),
  _Q(8, 'What is two-factor authentication?',
      ['An additional identity check', 'No password', 'Sharing passwords', 'A scam link'],
      'It adds another verification step on top of your password.'),
  _Q(9, 'You suspect online financial fraud in India. What should you do?',
      ['Call 1930 promptly', 'Wait for weeks', 'Delete the evidence', 'Share your OTP'],
      'Report financial cyber fraud quickly on 1930 or cybercrime.gov.in.'),
  _Q(10, 'Where should you download apps from?',
      ['Trusted official sources', 'Unknown links', 'Random messages', 'Strangers asking for PINs'],
      'Use official stores and review app permissions.'),
  _Q(11, 'A message says "Your KYC will expire today, click here". What is it?',
      ['Likely a phishing attempt', 'A genuine bank notice', 'A lottery win', 'A free gift'],
      'Banks do not send urgent KYC links over SMS or WhatsApp.'),
  _Q(12, 'A stranger says you won a lottery you never entered.',
      ['Ignore and report it', 'Pay the claim fee', 'Share your bank details', 'Reply with your Aadhaar'],
      'You cannot win a lottery you never entered. Asking for a fee is the scam.'),
  _Q(13, 'Which link looks the most suspicious?',
      ['hdfc-bank-rewards.xyz/login', 'hdfcbank.com', 'sbi.co.in', 'incometax.gov.in'],
      'Fake sites use extra words and odd domain endings.'),
  _Q(14, 'A "customer care" number comes up in a Google search. What is safest?',
      ['Get it from the official website or app', 'Call it right away', 'Trust the first result', 'Ask a stranger'],
      'Scammers plant fake support numbers in search results.'),
  _Q(15, 'A caller says they are from the bank and asks you to install a screen-sharing app.',
      ['Refuse and hang up', 'Install it', 'Share the code shown', 'Let them guide you'],
      'Screen-sharing apps let scammers see your OTPs and control your phone.'),
  _Q(16, 'You get a payment request on UPI from an unknown person.',
      ['Decline it', 'Approve it', 'Enter your PIN to check', 'Ask them to send an OTP'],
      'Never approve collect requests from people you do not know.'),
  _Q(17, 'Someone claims to be your relative and urgently asks for money from a new number.',
      ['Call the relative on their old number', 'Send money at once', 'Share your OTP', 'Keep it secret'],
      'Confirm identity through a number you already trust.'),
  _Q(18, 'Which one is a sign of a fake website?',
      ['No padlock and spelling mistakes', 'Official domain name', 'Clear contact details', 'Proper privacy policy'],
      'Check the domain carefully, and watch for typos and odd designs.'),
  _Q(19, 'Public Wi-Fi is open. What should you avoid doing on it?',
      ['Banking transactions', 'Reading news', 'Watching videos', 'Listening to music'],
      'Public Wi-Fi can be snooped on. Use mobile data for banking.'),
  _Q(20, 'You lose your phone. What should you do first?',
      ['Block the SIM and bank apps', 'Do nothing', 'Post about it online', 'Share your PIN with a friend'],
      'Acting fast stops misuse of UPI and banking apps.'),
  _Q(21, 'An email attachment is named "Invoice.exe". What should you do?',
      ['Do not open it', 'Open it', 'Forward it to colleagues', 'Disable antivirus first'],
      '.exe attachments in unexpected emails often carry malware.'),
  _Q(22, 'Someone online offers a "work from home" job paying per like or review.',
      ['Be careful, it is a common scam', 'Join immediately', 'Pay for the training kit', 'Share your card details'],
      'Task scams pay small amounts first, then ask you to deposit more.'),
  _Q(23, 'A shortened link (bit.ly) arrives from an unknown number.',
      ['Do not click it', 'Click quickly', 'Share it with friends', 'Enter your details'],
      'Short links hide the real destination, so check them before opening.'),
  _Q(24, 'Which information should you never share with a caller?',
      ['CVV, PIN and OTP', 'Your favourite colour', 'Your city name', 'Your language'],
      'CVV, PIN and OTP give direct access to your money.'),
  _Q(25, 'A refund is promised but you are asked to enter your UPI PIN.',
      ['It is a scam', 'Normal procedure', 'Required by the bank', 'Safe if they sound polite'],
      'A PIN is never needed to receive money.'),
  _Q(26, 'Your friend\'s account suddenly messages you asking for urgent money.',
      ['Call your friend to confirm', 'Send money immediately', 'Share your OTP', 'Ignore all safety rules'],
      'Hacked accounts are used to trick friends. Confirm by calling.'),
  _Q(27, 'What is phishing?',
      ['Tricking you into revealing private data', 'A type of fishing', 'A phone upgrade', 'A bank loan'],
      'Phishing uses fake messages or sites to steal your information.'),
  _Q(28, 'A delivery message asks you to pay a small fee via a link to release your parcel.',
      ['Check through the official courier app', 'Pay it fast', 'Enter your card details', 'Share the link'],
      'Fake delivery fee links are a common way to steal card details.'),
  _Q(29, 'How often should you review app permissions on your phone?',
      ['Regularly', 'Never', 'Only after a hack', 'Only once a year'],
      'Remove permissions that apps do not really need.'),
  _Q(30, 'You clicked a suspicious link by mistake. What next?',
      ['Change passwords and inform your bank', 'Ignore it', 'Click again to check', 'Delete your phone'],
      'Act fast: change passwords, enable 2FA and call 1930 if money was lost.'),
];

// ---------------- RUNTIME QUESTION ----------------

class _RunQ {
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  _RunQ(this.question, this.options, this.answerIndex, this.explanation);
}

/// Picks 10 questions without repeating until the full bank is used up.
/// Seen question ids are stored in SharedPreferences.
Future<List<_RunQ>> _buildQuiz() async {
  final rnd = Random();
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_seenKey);

  final seen = (prefs.getStringList(_seenKey) ?? [])
      .map(int.tryParse)
      .whereType<int>()
      .toSet();

  final unseen = _bank.where((q) => !seen.contains(q.id)).toList()
    ..shuffle(rnd);

  List<_Q> picked;
  Set<int> newSeen;

  if (unseen.length >= _quizLength) {
    // Enough fresh questions available.
    picked = unseen.take(_quizLength).toList();
    newSeen = {...seen, ...picked.map((q) => q.id)};
  } else {
    // Bank almost exhausted: use all remaining fresh ones, then start a
    // new cycle and top up from the already-seen ones.
    final others = _bank.where((q) => seen.contains(q.id)).toList()
      ..shuffle(rnd);
    final fill = others.take(_quizLength - unseen.length).toList();
    picked = [...unseen, ...fill];
    newSeen = fill.map((q) => q.id).toSet(); // new cycle begins
  }

  picked.shuffle(rnd); // random question order
  await prefs.setStringList(
    _seenKey,
    newSeen.map((e) => e.toString()).toList(),
  );

  return picked.map((q) {
    final correct = q.options.first;
    final shuffled = List<String>.of(q.options)..shuffle(rnd);
    return _RunQ(q.question, shuffled, shuffled.indexOf(correct), q.explanation);
  }).toList();
}

// ---------------- SCREEN ----------------

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<_RunQ> questions = [];
  bool loading = true;
  int index = 0;
  int score = 0;
  int? selected;
  bool answered = false;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() => loading = true);
    final qs = await _buildQuiz();
    if (!mounted) return;
    setState(() {
      questions = qs;
      index = 0;
      score = 0;
      selected = null;
      answered = false;
      finished = false;
      loading = false;
    });
  }

  void _choose(int i) {
    if (answered) return;
    setState(() {
      selected = i;
      answered = true;
      if (i == questions[index].answerIndex) score++;
    });
  }

  void _next() {
    if (index == questions.length - 1) {
      setState(() => finished = true);
    } else {
      setState(() {
        index++;
        selected = null;
        answered = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Scam Awareness Quiz',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: _dark,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [_dark, _purple]),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF1ECFF), Color(0xFFE2D7FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : finished
                    ? _result()
                    : _quiz(),
          ),
        ),
      ),
    );
  }

  // ---------- QUESTION VIEW ----------

  Widget _quiz() {
    final q = questions[index];
    final isLast = index == questions.length - 1;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'Question ${index + 1} of ${questions.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _dark,
                      fontSize: 15,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded,
                            color: Colors.amber, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '$score',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _purple,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: (index + 1) / questions.length),
                  duration: const Duration(milliseconds: 400),
                  builder: (_, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 10,
                    color: _purple,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.08, 0),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: ListView(
              key: ValueKey(index),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              children: [
                _questionCard(q),
                const SizedBox(height: 18),
                for (int i = 0; i < q.options.length; i++) _option(q, i),
                if (answered) _explanation(q),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: answered ? _next : null,
              child: Text(
                isLast ? 'See Results' : 'Next Question',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _questionCard(_RunQ q) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A24C4), _dark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _purple.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.help_outline_rounded,
                color: Colors.amber, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              q.question,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                height: 1.35,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _option(_RunQ q, int i) {
    final isCorrect = answered && i == q.answerIndex;
    final isWrong = answered && i == selected && i != q.answerIndex;

    Color bg = Colors.white;
    Color border = Colors.transparent;
    Color accent = _purple;
    IconData? trailing;

    if (isCorrect) {
      bg = const Color(0xFFE6F7EC);
      border = Colors.green;
      accent = Colors.green;
      trailing = Icons.check_circle_rounded;
    } else if (isWrong) {
      bg = const Color(0xFFFDE9E9);
      border = Colors.red;
      accent = Colors.red;
      trailing = Icons.cancel_rounded;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 2),
          boxShadow: [
            BoxShadow(
              color: _purple.withValues(alpha: 0.10),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _choose(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      String.fromCharCode(65 + i), // A, B, C, D
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      q.options[i],
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: _dark,
                      ),
                    ),
                  ),
                  if (trailing != null) Icon(trailing, color: accent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _explanation(_RunQ q) {
    final correct = selected == q.answerIndex;
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border(
          left: BorderSide(
            color: correct ? Colors.green : Colors.orange,
            width: 5,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            correct ? Icons.celebration_rounded : Icons.lightbulb_rounded,
            color: correct ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  correct ? 'Correct!' : 'Not quite',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: correct ? Colors.green : Colors.orange.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  q.explanation,
                  style: const TextStyle(
                      fontSize: 14, height: 1.4, color: _body),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- RESULT VIEW ----------

  Widget _result() {
    final total = questions.length;
    final ratio = score / total;
    final message = score >= 9
        ? 'Excellent! You are scam-proof.'
        : score >= 7
            ? 'Great job! Keep staying alert.'
            : score >= 5
                ? 'Good start. Revise the tips and try again.'
                : 'Keep learning safe online habits.';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: _purple.withValues(alpha: 0.18),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events_rounded,
                  color: Colors.amber, size: 64),
              const SizedBox(height: 8),
              const Text(
                'Quiz Completed!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: _dark,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: 140,
                height: 140,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: ratio),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: v,
                        strokeWidth: 12,
                        color: _purple,
                        backgroundColor: const Color(0xFFE4DAFF),
                      ),
                      Center(
                        child: Text(
                          '$score / $total',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: _dark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: _body,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: _start, // builds a NEW set of 10 questions
                  icon: const Icon(Icons.refresh),
                  label: const Text('Play Again (New Questions)'),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}