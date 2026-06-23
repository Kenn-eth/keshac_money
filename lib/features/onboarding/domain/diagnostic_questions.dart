import 'package:moneta/core/constants/pillars.dart';
import 'package:moneta/features/onboarding/domain/diagnostic_models.dart';

/// The 10-question diagnostic — two questions per pillar. Short, guest-friendly,
/// and Nigeria-aware. Option order runs healthiest → least healthy.
const List<DiagnosticQuestion> kDiagnosticQuestions = [
  // --- Spend ---
  DiagnosticQuestion(
    id: 'spend_control',
    pillar: Pillar.spend,
    prompt: 'How often does your spending feel out of control before month-end?',
    options: [
      AnswerOption('Almost never', 100),
      AnswerOption('Rarely', 75),
      AnswerOption('Sometimes', 40),
      AnswerOption('Most months', 10),
    ],
  ),
  DiagnosticQuestion(
    id: 'spend_wants',
    pillar: Pillar.spend,
    prompt: 'How much of your spending goes to wants — eating out, '
        'subscriptions, impulse buys — versus needs?',
    options: [
      AnswerOption('Mostly needs', 90),
      AnswerOption('A fair balance', 60),
      AnswerOption('Mostly wants', 25),
      AnswerOption("I'm not sure", 40),
    ],
  ),
  // --- Save ---
  DiagnosticQuestion(
    id: 'save_runway',
    pillar: Pillar.save,
    prompt: 'If your income stopped today, how long could your savings cover '
        'your expenses?',
    options: [
      AnswerOption('6 months or more', 100),
      AnswerOption('3 to 6 months', 80),
      AnswerOption('1 to 3 months', 50),
      AnswerOption('Less than a month', 15),
    ],
  ),
  DiagnosticQuestion(
    id: 'save_habit',
    pillar: Pillar.save,
    prompt: 'Do you set money aside each month?',
    options: [
      AnswerOption('Always, automatically', 95),
      AnswerOption('Usually', 70),
      AnswerOption('Sometimes', 40),
      AnswerOption('Rarely or never', 10),
    ],
  ),
  // --- Borrow ---
  DiagnosticQuestion(
    id: 'borrow_load',
    pillar: Pillar.borrow,
    prompt: 'Do you currently owe money on loan apps or other borrowing?',
    options: [
      AnswerOption('None at all', 100),
      AnswerOption('One small loan', 60),
      AnswerOption('A few', 30),
      AnswerOption("Several — it's a strain", 5),
    ],
  ),
  DiagnosticQuestion(
    id: 'borrow_apr',
    pillar: Pillar.borrow,
    prompt: 'Do you know the true annual interest rate on money you borrow?',
    options: [
      AnswerOption("I don't borrow", 100),
      AnswerOption('Yes, I know it', 85),
      AnswerOption('Roughly', 45),
      AnswerOption('No idea', 20),
    ],
  ),
  // --- Earn ---
  DiagnosticQuestion(
    id: 'earn_shape',
    pillar: Pillar.earn,
    prompt: 'Which best describes your income?',
    options: [
      AnswerOption('Salary plus a steady side income', 95),
      AnswerOption('A single steady salary', 85),
      AnswerOption('Irregular, from several sources', 55),
      AnswerOption('Unpredictable or seasonal', 30),
    ],
  ),
  DiagnosticQuestion(
    id: 'earn_trend',
    pillar: Pillar.earn,
    prompt: 'Over the last six months, your income has mostly...',
    options: [
      AnswerOption('Grown', 90),
      AnswerOption('Held steady', 75),
      AnswerOption('Swung up and down', 45),
      AnswerOption('Dropped', 25),
    ],
  ),
  // --- Plan ---
  DiagnosticQuestion(
    id: 'plan_goal',
    pillar: Pillar.plan,
    prompt: 'Do you have a specific savings goal you are working toward?',
    options: [
      AnswerOption("Yes, and I'm on track", 95),
      AnswerOption('Yes, but behind', 65),
      AnswerOption('Only a vague idea', 40),
      AnswerOption('None right now', 15),
    ],
  ),
  DiagnosticQuestion(
    id: 'plan_confidence',
    pillar: Pillar.plan,
    prompt: 'How confident do you feel about your financial future?',
    options: [
      AnswerOption('Very confident', 90),
      AnswerOption('Somewhat', 65),
      AnswerOption('Not very', 40),
      AnswerOption('Anxious about it', 20),
    ],
  ),
];
