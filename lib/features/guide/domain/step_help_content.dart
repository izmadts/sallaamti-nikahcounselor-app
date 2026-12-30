// Per-step help (owner decision, 28 Nov 2026): every step of the app carries
// a short tooltip — what to do here, and what to be careful about — drawn
// from the existing guide (guide_content.dart), rewritten in plain words for
// counselors who don't read much. Shown by StepHelpButton / StepHelpStrip.
// Kept as local Dart like the guide itself: it rarely changes and must work
// offline. Urdu and English are kept fully separate (never mixed).
class StepHelp {
  final String title;
  final List<String> todo;
  final List<String> careful;
  const StepHelp({required this.title, required this.todo, required this.careful});
}

enum HelpStep { today, clients, addClient, overview, requirements, register, shortlist, proposals, messages, browse, interests, packages }

class StepHelpContent {
  static StepHelp of(HelpStep step, String languageCode) => (languageCode == 'ur' ? _ur : _en)[step]!;

  static const _ur = <HelpStep, StepHelp>{
    HelpStep.today: StepHelp(
      title: 'آج کا کام',
      todo: [
        'یہاں آپ کے آج کے سارے کام لکھے ہیں — اوپر سے شروع کریں۔',
        'ہر کام پر بڑا بٹن دبائیں: فون، رجسٹر، یا رشتے۔',
        'نارنجی نشان والے کلائنٹ کی تصدیق باقی ہے — فیس لی ہو تو "فیس کی رسید اپ لوڈ کریں"، ورنہ "نمائندے کو بتائیں" دبائیں۔',
        'دن شروع کریں تو اوپر "آن لائن" دبائیں، ختم ہو تو "آف لائن"۔',
      ],
      careful: [
        'کام ہو جائے تو کلائنٹ کی حیثیت ضرور بدلیں، ورنہ وہ کام یہاں دوبارہ آئے گا۔',
      ],
    ),
    HelpStep.clients: StepHelp(
      title: 'میرے کلائنٹ',
      todo: [
        'یہ آپ کے سارے کلائنٹ ہیں۔ کسی پر دبا کر اس کا صفحہ کھولیں۔',
        'نیا کلائنٹ ملا ہو تو نیچے "نیا کلائنٹ" بٹن دبائیں۔',
        'اوپر کے بٹن: کالیں باقی، آج ملی، آج بدلی۔ کارڈ پر "پروفائل بنائیں" ہو تو پہلے پروفائل بنائیں۔',
        'رنگ دیکھیں: سبز = کام شروع کریں، نارنجی = تصدیق باقی، سرخ = تصدیق رد۔',
      ],
      careful: [
        'نارنجی یا سرخ کلائنٹ کے لیے ابھی رشتے نہ بھیجیں — پہلے فیس اور تصدیق مکمل کروائیں۔',
      ],
    ),
    HelpStep.addClient: StepHelp(
      title: 'نیا کلائنٹ',
      todo: [
        'نام، فون نمبر اور جنس لکھیں۔ کلائنٹ خود بخود آپ کا ہو جائے گا۔',
        'بتائیں کلائنٹ کہاں سے آیا: واٹس ایپ، فیس بک، انسٹاگرام یا کسی کے ذریعے۔',
      ],
      careful: [
        'نمبر غور سے لکھیں — اسی نمبر پر آپ کلائنٹ سے بات کریں گے۔',
        'جو کلائنٹ آپ خود بنائیں وہ ہمیشہ آپ کا ہی رہتا ہے۔',
        'ایک شخص کی ایک ہی لیڈ: نمبر پہلے سے ہو تو ایپ وہ لیڈ دکھائے گی — وہی کھولیں، دوسری نہ بنائیں۔',
      ],
    ),
    HelpStep.overview: StepHelp(
      title: 'کلائنٹ کا خلاصہ',
      todo: [
        'سب سے اوپر رنگین خانہ بتاتا ہے کہ اب کیا کرنا ہے — اسی کا بٹن دبائیں۔',
        'رجسٹر نہیں ہوا تو "رجسٹر کریں" دبائیں۔',
        '"رشتے کی پسند" میں لکھیں کہ کلائنٹ کیسا رشتہ چاہتا ہے۔',
        'تصدیق ہو جائے تو کلائنٹ کو پیکج بتائیں اور "پیکج منتخب کریں" دبائیں۔',
      ],
      careful: [
        'تصدیقی فیس آپ لے سکتے ہیں: "فیس کی رسید اپ لوڈ کریں" دبا کر رسید کی صاف تصویر لگائیں (TID اختیاری)۔ CR چیک کرتی ہے، ایڈمن تصدیق کرتا ہے۔',
        'لیڈ بند کرنی ہو تو وجہ لکھیں — ایڈمن کی منظوری تک لیڈ کھلی رہتی ہے۔',
        'کلائنٹ کا شناختی کارڈ یا تصویر خود نہ مانگیں۔',
      ],
    ),
    HelpStep.requirements: StepHelp(
      title: 'رشتے کی پسند',
      todo: [
        'کلائنٹ سے پوچھیں: عمر، شہر، مسلک، تعلیم، اور شادی شدہ/غیر شادی شدہ۔',
        'جو بتائیں وہی چنیں — سب لازمی نہیں۔ پھر "محفوظ کریں" دبائیں۔',
        'اسی پسند سے رشتے ڈھونڈتے وقت فلٹر خود لگ جاتے ہیں۔',
      ],
      careful: [
        'یہ کلائنٹ کو نظر نہیں آتا، پھر بھی الفاظ سادہ اور باادب رکھیں۔',
      ],
    ),
    HelpStep.register: StepHelp(
      title: 'رجسٹریشن',
      todo: [
        'ہر حصہ بھر کر "محفوظ کریں اور آگے" دبائیں — ہر حصہ خود محفوظ ہو جاتا ہے۔',
        'آخر میں کلائنٹ کا لاگ اِن نظر آئے گا — اسے کاپی کر کے کلائنٹ کو بھیجیں۔',
        'کلائنٹ کو اسی کے نمبر سے رجسٹر کریں۔ اس نمبر پر اس کا اکاؤنٹ پہلے سے ہو تو ایپ وہی استعمال کرتی ہے۔',
        'رجسٹریشن کے بعد فیس لی ہو تو کلائنٹ کے صفحے پر "فیس کی رسید اپ لوڈ کریں" دبائیں۔',
      ],
      careful: [
        'رجسٹر کے بعد کلائنٹ "تصدیق باقی" (نارنجی) میں رہے گا — اس دوران رشتے نہیں بھیجے جا سکتے۔',
        'فیس آپ نے نہیں لی تو "نمائندے کو بتائیں" دبا کر کسٹمر سروس کو اطلاع دیں۔',
      ],
    ),
    HelpStep.shortlist: StepHelp(
      title: 'چنے ہوئے رشتے',
      todo: [
        '"شارٹ لسٹ میں شامل کریں" دبا کر رشتے ڈھونڈیں — پسند کے فلٹر خود لگے ہوں گے۔',
        '"واٹس ایپ پر شیئر کریں" سے رشتے کی تفصیل کلائنٹ کو بھیجیں۔',
        'کلائنٹ کو رشتہ پسند آئے تو "حتمی قرار دیں" دبائیں — رشتہ تجاویز میں چلا جائے گا۔',
      ],
      careful: [
        'کسی رشتے کا نام، فون نمبر یا تصویر کبھی شیئر نہ کریں — ایپ صرف محفوظ تفصیل شیئر کرتی ہے۔',
        'رشتے کے گھر والوں سے خود رابطہ نہ کریں — "رابطے کی درخواست" استعمال کریں۔',
      ],
    ),
    HelpStep.proposals: StepHelp(
      title: 'تجاویز',
      todo: [
        'حتمی قرار دیے گئے رشتے یہاں آتے ہیں۔',
        'کلائنٹ ہاں کہہ دے تو اوپر "حتمی رشتہ" کا کارڈ نظر آئے گا۔',
        'زیادہ رشتے ایک ساتھ بھیجنے ہوں تو "نیا گروپ" بنائیں (ایک گروپ میں 5 تک)، پھر "بھیجیں" دبائیں۔',
      ],
      careful: [
        'پیکج کی حد سے زیادہ رشتے نہیں بھیجے جا سکتے — پیکج ختم ہو تو پہلے نیا پیکج لیں۔',
      ],
    ),
    HelpStep.messages: StepHelp(
      title: 'پیغامات',
      todo: [
        'یہاں کلائنٹ سے ایپ میں بات کریں۔',
        'اگر کلائنٹ ممبر ایپ استعمال نہیں کرتا تو واٹس ایپ یا فون پر بات کریں۔',
      ],
      careful: [
        'پیغامات کی نگرانی ہوتی ہے — باادب رہیں اور کوئی ذاتی نمبر یا لنک نہ بھیجیں۔',
      ],
    ),
    HelpStep.browse: StepHelp(
      title: 'رشتے دیکھیں',
      todo: [
        'یہاں تصدیق شدہ رشتے نظر آتے ہیں۔ اوپر فلٹر سے عمر، شہر وغیرہ چنیں۔',
        'کسی رشتے پر دبا کر پوری تفصیل دیکھیں۔',
      ],
      careful: [
        'شناختی کارڈ، تصویر اور فون نمبر آپ کو کبھی نظر نہیں آتے — یہ جان بوجھ کر ہے۔',
        'کچھ رشتے "خفیہ" ہوتے ہیں اور تلاش میں نہیں آتے۔',
      ],
    ),
    HelpStep.interests: StepHelp(
      title: 'دلچسپیاں',
      todo: [
        'جن لوگوں نے آپ کے کلائنٹ کی پروفائل پسند کی، وہ یہاں ہیں۔',
        'کلائنٹ سے پوچھ کر "قبول" یا "رد" دبائیں۔',
      ],
      careful: [
        'کلائنٹ سے پوچھے بغیر قبول نہ کریں۔',
      ],
    ),
    HelpStep.packages: StepHelp(
      title: 'پیکج',
      todo: [
        'کلائنٹ کو پیکج کی قیمت اور فائدے بتائیں۔',
        'کلائنٹ مان جائے تو پیکج چنیں اور ادائیگی کی رسید کی تصویر لگائیں۔',
      ],
      careful: [
        'ادائیگی کی آخری تصدیق ایڈمن کرتا ہے — رسید درست اور صاف ہو۔',
        'آپ کا سکور اور لیول بکنے والے پیکجز سے بنتا ہے۔',
      ],
    ),
  };

  static const _en = <HelpStep, StepHelp>{
    HelpStep.today: StepHelp(
      title: "Today's work",
      todo: [
        'All your work for today is listed here, start from the top.',
        'Press the big button on each task: Call, Register or Matches.',
        'An orange marker means verification is pending: fee collected? Press "Upload fee receipt", otherwise "Tell representative".',
        'Press "Online" at the top when you start, "Offline" when you finish.',
      ],
      careful: [
        "Once a task is done, update the client's status, or the task will keep coming back here.",
      ],
    ),
    HelpStep.clients: StepHelp(
      title: 'My clients',
      todo: [
        'These are all your clients. Tap one to open their page.',
        'Got a new client? Press "Add client" at the bottom.',
        'Chips at the top: Calls due, Given today, Changed today. A card that says "Make profile" needs its profile first.',
        'Read the colours: green = start working, orange = verification pending, red = verification rejected.',
      ],
      careful: [
        "Don't send matches to an orange or red client yet — get the fee and verification done first.",
      ],
    ),
    HelpStep.addClient: StepHelp(
      title: 'New client',
      todo: [
        'Enter the name, phone number and gender. The client is assigned to you automatically.',
        'Say where the client came from: WhatsApp, Facebook, Instagram or a referral.',
      ],
      careful: [
        "Type the number carefully — it's the number you'll use to talk to the client.",
        'A client you create yourself always stays yours.',
        'One lead per person: if the number is already on a lead, the app shows that lead. Open it instead of making another.',
      ],
    ),
    HelpStep.overview: StepHelp(
      title: 'Client overview',
      todo: [
        'The coloured box at the top tells you what to do next, press its button.',
        'Not registered yet? Press "Register".',
        'Under "Match preferences", note what kind of match the client wants.',
        'Once verified, tell the client about the packages and press "Select package".',
      ],
      careful: [
        'You may collect the verification fee: press "Upload fee receipt" and add a clear photo (the TID is optional). CR checks it, the admin verifies.',
        'To close a lead, write the reason. It stays open until the admin approves.',
        "Don't ask the client for their CNIC or photo yourself.",
      ],
    ),
    HelpStep.requirements: StepHelp(
      title: 'Match preferences',
      todo: [
        'Ask the client: age, city, sect, education and marital status.',
        'Pick only what they tell you. Nothing is required. Then press "Save".',
        'These preferences pre-fill the filters when you search for matches.',
      ],
      careful: [
        "The client doesn't see this, but keep the wording simple and respectful.",
      ],
    ),
    HelpStep.register: StepHelp(
      title: 'Registration',
      todo: [
        'Fill each part and press "Save & continue" (every part saves on its own.)',
        "At the end you'll see the client's login — copy it and send it to the client.",
        "Register the client with their own number. If they already have an account with it, the app uses that account.",
        'Fee collected? After registering press "Upload fee receipt" on the client\'s page.',
      ],
      careful: [
        'After registering, the client stays "Verification pending" (orange). No matches can be sent meanwhile.',
        'If you did not collect the fee, press "Tell representative" to let customer service know.',
      ],
    ),
    HelpStep.shortlist: StepHelp(
      title: 'Shortlist',
      todo: [
        'Press "Add to shortlist" to search, the preference filters are already applied.',
        'Use "Share on WhatsApp" to send a match\'s details to the client.',
        'When the client likes one, press "Mark final" (it moves to Proposals.)',
      ],
      careful: [
        "Never share a match's name, phone number or photo — the app only shares safe details.",
        'Never contact a match\'s family yourself. Use "Request contact".',
      ],
    ),
    HelpStep.proposals: StepHelp(
      title: 'Proposals',
      todo: [
        'Matches you marked final land here.',
        'When the client says yes, a "Final match" card appears at the top.',
        'To send several at once, create a "New batch" (up to 5), then press "Send".',
      ],
      careful: [
        "You can't send more than the client's package allows — renew the package first if it has run out.",
      ],
    ),
    HelpStep.messages: StepHelp(
      title: 'Messages',
      todo: [
        'Chat with the client inside the app here.',
        "If the client doesn't use the member app, talk on WhatsApp or by phone instead.",
      ],
      careful: [
        'Messages are moderated, stay respectful and never send personal numbers or links.',
      ],
    ),
    HelpStep.browse: StepHelp(
      title: 'Browse matches',
      todo: [
        'Verified profiles are shown here. Use the filters at the top for age, city and more.',
        'Tap a profile to see its full details.',
      ],
      careful: [
        "You'll never see CNICs, photos or phone numbers. That's intentional.",
        'Some profiles are "confidential" and never appear in search.',
      ],
    ),
    HelpStep.interests: StepHelp(
      title: 'Interests',
      todo: [
        "People who liked your client's profile are listed here.",
        'Ask your client, then press "Accept" or "Decline".',
      ],
      careful: [
        "Never accept without asking your client first.",
      ],
    ),
    HelpStep.packages: StepHelp(
      title: 'Packages',
      todo: [
        "Tell the client the package's price and benefits.",
        'Once they agree, pick the package and attach a photo of the payment receipt.',
      ],
      careful: [
        'Admin gives the final confirmation of payment. Make sure the receipt is clear and correct.',
        'Your score and level are built from the packages you sell.',
      ],
    ),
  };
}
