// This app's own reference guide, kept in sync with its actual screens
// (29 Dec 2026): bottom bar Today's work / Clients / Matches / Help & more,
// each client's Overview / Shortlist / Proposals / Messages tabs, the
// attendance card, My work, the stage tag with Make / Complete profile,
// New Nikah Profile, one lead per person, and the counselor collecting the
// verification fee (CR checks, admin verifies). The website's guide
// (guide/partials/matchmaker.blade.php) says the same things.
// **word** renders bold; a paragraph starting with "• " renders as a bullet.
class GuideSection {
  final String title;
  final List<String> paragraphs;
  const GuideSection({required this.title, required this.paragraphs});
}

class GuideContent {
  static List<GuideSection> forLocale(String languageCode) => languageCode == 'ur' ? _ur : _en;

  static const _en = <GuideSection>[
    GuideSection(title: 'Your Role', paragraphs: [
      'As a Nikah Counselor you help families find a match on Sallaamti: you call the leads given to you, make their Nikah profile, collect the verification fee, learn what they are looking for, and send them suitable proposals.',
      'This app is your own workspace. You only see the clients assigned to you.',
    ]),
    GuideSection(title: 'Privacy & Security: Read This First', paragraphs: [
      '• **CNIC, photos and contact details of candidates are never shown to you.** Work from age, city, education, profession and the other profile fields. For an introduction use **Request Contact** on the candidate\'s profile; the admin approves it.',
      '• **A client\'s phone number shows partly hidden (0345•••4567).** Use the **Call** / **WhatsApp** buttons on their card, or the **Messages** tab. Every tap is recorded for the office.',
      '• **Never contact a family outside the system**, even if you know a name or area.',
      '• **Requirements notes are working notes.** Keep the words plain and respectful.',
      '• **Some profiles never appear in search. That is intentional** ("confidential" profiles).',
    ]),
    GuideSection(title: 'Start of the Day: Online, Break, Offline', paragraphs: [
      'The card at the top of **Today\'s work** is your attendance. Press **Online** when you start work, **Break** when you step away (say why), and **Offline** when you finish.',
      'Office counselors share their location only at the moment they press Online. Nothing is tracked in secret.',
    ]),
    GuideSection(title: 'Today\'s Work, Explained', paragraphs: [
      '• **My work**: what you did in the chosen period (Today, Yesterday, 7 days, 30 days…), compared with the period before. The bar shows your verified clients against your daily target. Tap it to see the list.',
      '• **💍 New Nikah Profile**: for a new person who wants a profile right now. Fill in their details, then the profile wizard opens.',
      '• **Tasks**: the work waiting for you, most urgent first. Press the big button on each task.',
      '• **Your leads**: Calls Due Today, New Leads, Registered and Active batches. Tap a tile to see those clients.',
      'The bottom bar: **Today\'s work**, **Clients**, **Matches** (candidates and interests) and **Help & more** (this guide, commission, performance, certification, logout).',
    ]),
    GuideSection(title: 'My Clients, Explained', paragraphs: [
      '• The chips at the top filter the list: **All**, **Calls due**, **Given today** (leads the office gave you today), **Changed today**, and each status.',
      '• Every card shows the client\'s **stage tag**: no profile yet, profile pending, fee due, fee sent, verified. If the profile is missing or unfinished, the card has a **Make profile** / **Complete profile** button.',
      '• The card also shows the office\'s facts about the lead (city, source, notes) and **Follow-ups 1 of 3**.',
    ]),
    GuideSection(title: 'The Lead Statuses', paragraphs: [
      '• **New** → **Contacted** (you reached them) → **Follow-up** (call again) → **No WhatsApp** (only phone works).',
      '• **Account Created** → **Profile · Payment Pending** → **Verified**. These come once the client has a profile.',
      '• **Closed**: the lead ends. Wrong numbers and "not interested" are closed too, with the reason.',
      '• After each call press **Call done? Update**, choose what happened and the next call date (at most **30 days** ahead). Each lead has **3 follow-ups**; after the 3rd move it forward or the admin decides.',
      '• **Closing needs the admin.** Write the reason (at least 10 letters). The lead stays open until the admin approves. If the admin does not approve, a note on the card asks you to call again.',
      '• The office\'s details of a lead (name, phone, email, gender, source) are locked. An empty one you may fill. In Notes you can add, not remove.',
    ]),
    GuideSection(title: 'Step 1: Add a Client', paragraphs: [
      'Press **Add Client** and enter the name, phone number and gender. The client is assigned to you.',
      '**One lead per person.** If the number or email is already on a lead, the app refuses and shows that lead (number, status and counselor). Open that lead instead of making a second one. If it is with another counselor, ask the admin.',
    ]),
    GuideSection(title: 'Step 2: Make the Nikah Profile', paragraphs: [
      'On the client\'s card or page press **Make profile** (or **Complete profile** to finish one). Fill each part and press **Save & continue**; every part saves on its own.',
      'Register the client with **their own number** from the lead. If they already have a Sallaamti account with that number, the app uses that account (and its profile, if it has one) instead of saying "already registered". If another person\'s account has the number, the app names it: ask the admin.',
      'A brand-new account gets a login password at the end. Copy it and send it to the client.',
    ]),
    GuideSection(title: 'Step 3: Verification and the Fee', paragraphs: [
      'Every member must be verified before matchmaking starts.',
      '• You may collect the verification fee yourself: on the client\'s page press **Upload fee receipt**, choose JazzCash or bank and attach a clear photo of the receipt (the TID is optional).',
      '• **Customer service (CR) checks** the receipt, then **the admin confirms the payment and verifies the profile**. You can\'t confirm it yourself.',
      '• While the fee or the check is waiting, the client shows orange (**Verification pending**) and their Shortlist and Proposals stay locked. If no upload button shows, press **Tell representative**.',
      '• Clients who come from Sallaamti itself may arrive already green (**Verified**): call them, ask their preferences and offer a package.',
    ]),
    GuideSection(title: 'Step 4: Capture Requirements', paragraphs: [
      'On the client\'s Overview open **Match preferences**: age, city, sect, education, marital status, income and other preferences. Fill only what the client told you.',
      'The client doesn\'t see this. The Shortlist search and Matches use it as filters.',
    ]),
    GuideSection(title: 'Step 5: Shortlist and Proposals', paragraphs: [
      'In the **Shortlist** tab press **+ Add to Shortlist**. Your saved preferences are already applied as filters.',
      '• **Share on WhatsApp** copies safe details only (age, city, sect, education, profession, marital status, height).',
      '• **Mark Final** when the client likes a candidate: it moves to **Proposals** with a 7-day follow-up.',
      'In **Proposals** you can send batches (up to 5 candidates each). When the client says yes, a **💍 Final Match** card appears at the top.',
      'In **Matches** you only see candidates who fit one of your verified clients. **Interests** shows people who liked your client\'s profile: ask your client, then Accept or Decline.',
    ]),
    GuideSection(title: 'Step 6: Sell a Package', paragraphs: [
      'Once a client is verified, tell them about the packages and press **Select package**. If they paid you, attach the receipt. Only the admin confirms a payment.',
      'Your Quality Score and level are built from the packages you sell.',
    ]),
    GuideSection(title: 'Staying in Touch', paragraphs: [
      'Each client page has a **Messages** tab, a moderated chat the client sees in their member app. If the client doesn\'t use the app (see the app-activity badge on Overview), use the Call / WhatsApp buttons.',
      'Every action is logged in the client\'s **Activity timeline**, so you can pick up their history at a glance.',
    ]),
    GuideSection(title: 'Your Level & Performance', paragraphs: [
      'Tap your avatar or open **My Performance** to see your Quality Score and what you still need for the next level. Levels go up automatically, and higher levels earn a higher commission on every sale.',
    ]),
    GuideSection(title: 'What\'s Outside Your Access', paragraphs: [
      'Approving profiles, **confirming** a verification or package payment, closing a lead without approval, merging duplicate leads, seeing CNIC images or a client\'s full number: these are the admin\'s. Ask an admin when you need one of them.',
    ]),
    GuideSection(title: 'Quick Checklist', paragraphs: [
      '• Start work → press **Online**.',
      '• Check **Calls Due Today** first, then **Given today**.',
      '• After each call → **Call done? Update** with the next date.',
      '• New person → **Add Client** (or **💍 New Nikah Profile**). Already on a lead? Open that one.',
      '• Card says Make profile → make it with the client\'s own number.',
      '• Fee collected → **Upload fee receipt** (a clear photo is enough). CR checks, admin verifies.',
      '• Verified → preferences, Shortlist, **Mark Final**, package.',
      '• Want to close a lead → write the reason; the admin approves.',
      '• Done for the day → press **Offline**.',
    ]),
  ];

  static const _ur = <GuideSection>[
    GuideSection(title: 'آپ کا کردار', paragraphs: [
      'نکاح کونسلر کے طور پر آپ سلامتی پر خاندانوں کو رشتہ ڈھونڈنے میں مدد کرتے ہیں: آپ کو دی گئی لیڈز کو کال کرنا، ان کی نکاح پروفائل بنانا، تصدیقی فیس لینا، یہ سمجھنا کہ وہ کیسا رشتہ چاہتے ہیں، اور مناسب رشتے بھیجنا۔',
      'یہ ایپ آپ کا اپنا ورک اسپیس ہے۔ اس میں صرف آپ کو دیے گئے کلائنٹ نظر آتے ہیں۔',
    ]),
    GuideSection(title: 'رازداری اور حفاظت: یہ پہلے پڑھیں', paragraphs: [
      '• **رشتوں کا شناختی کارڈ، تصاویر اور رابطہ نمبر آپ کو کبھی نظر نہیں آتے۔** عمر، شہر، تعلیم، پیشہ اور دوسری تفصیل سے کام لیں۔ تعارف کے لیے رشتے کی پروفائل پر **رابطے کی درخواست** دیں؛ ایڈمن منظوری دیتا ہے۔',
      '• **کلائنٹ کا نمبر آدھا چھپا نظر آتا ہے (0345•••4567)۔** کارڈ پر **کال** / **واٹس ایپ** بٹن یا **پیغامات** ٹیب استعمال کریں۔ ہر بٹن دفتر کے لیے ریکارڈ ہوتا ہے۔',
      '• **سسٹم سے باہر کسی خاندان سے رابطہ نہ کریں**، چاہے نام یا علاقہ معلوم ہو۔',
      '• **رشتے کی پسند کے نوٹس کام کے نوٹس ہیں۔** الفاظ سادہ اور باادب رکھیں۔',
      '• **کچھ پروفائلز تلاش میں کبھی نہیں آتیں۔ یہ جان بوجھ کر ہے** ("خفیہ" پروفائلز)۔',
    ]),
    GuideSection(title: 'دن کا آغاز: آن لائن، وقفہ، آف لائن', paragraphs: [
      '**آج کا کام** کے اوپر والا کارڈ آپ کی حاضری ہے۔ کام شروع کریں تو **آن لائن** دبائیں، کچھ دیر کے لیے جائیں تو **وقفہ** (وجہ بتائیں)، اور کام ختم ہو تو **آف لائن**۔',
      'دفتر کے کونسلر کی لوکیشن صرف آن لائن دبانے کے وقت لی جاتی ہے۔ چھپ کر کچھ ریکارڈ نہیں ہوتا۔',
    ]),
    GuideSection(title: 'آج کا کام سمجھیں', paragraphs: [
      '• **میرا کام**: چنے ہوئے وقت (آج، کل، 7 دن، 30 دن…) میں آپ نے کیا کیا، پچھلے وقت کے مقابلے میں۔ پٹی آپ کے تصدیق شدہ کلائنٹ روزانہ ہدف کے مقابلے میں دکھاتی ہے۔ دبائیں تو فہرست کھلتی ہے۔',
      '• **💍 نیا نکاح پروفائل**: نئے شخص کے لیے جو ابھی پروفائل بنوانا چاہتا ہے۔ اس کی تفصیل بھریں، پھر پروفائل فارم کھلے گا۔',
      '• **کام**: آپ کے انتظار میں کام، سب سے ضروری پہلے۔ ہر کام پر بڑا بٹن دبائیں۔',
      '• **آپ کی لیڈز**: آج کی کالز، نئے کلائنٹس، رجسٹرڈ اور جاری تجاویز۔ کسی خانے پر دبا کر وہ کلائنٹ دیکھیں۔',
      'نیچے کا بار: **آج کا کام**، **کلائنٹس**، **رشتے** (امیدوار اور دلچسپیاں) اور **مدد اور مزید** (یہ گائیڈ، کمیشن، کارکردگی، سرٹیفیکیشن، لاگ آؤٹ)۔',
    ]),
    GuideSection(title: 'میرے کلائنٹ سمجھیں', paragraphs: [
      '• اوپر کے بٹن فہرست چھانٹتے ہیں: **سب**، **کالیں باقی**، **آج ملی** (آج دفتر نے دی ہوئی لیڈز)، **آج بدلی**، اور ہر اسٹیٹس۔',
      '• ہر کارڈ پر کلائنٹ کا **مرحلہ** لکھا ہوتا ہے: ابھی پروفائل نہیں، پروفائل باقی، فیس باقی، فیس بھیج دی، تصدیق شدہ۔ پروفائل نہ ہو یا ادھوری ہو تو کارڈ پر **پروفائل بنائیں** / **پروفائل مکمل کریں** بٹن ہوتا ہے۔',
      '• کارڈ پر دفتر کی دی ہوئی تفصیل (شہر، ذریعہ، نوٹس) اور **فالو اپ: 3 میں سے 1** بھی نظر آتا ہے۔',
    ]),
    GuideSection(title: 'لیڈ کے اسٹیٹس', paragraphs: [
      '• **نیا** ← **رابطہ ہو گیا** ← **فالو اپ** (دوبارہ کال) ← **واٹس ایپ نہیں** (صرف فون چلتا ہے)۔',
      '• **اکاؤنٹ بن گیا** ← **پروفائل · ادائیگی باقی** ← **تصدیق شدہ**۔ یہ تب آتے ہیں جب کلائنٹ کی پروفائل بن جائے۔',
      '• **بند**: لیڈ ختم۔ غلط نمبر اور "دلچسپی نہیں" بھی وجہ لکھ کر بند ہی کی جاتی ہیں۔',
      '• ہر کال کے بعد **کال ہو گئی؟ اپ ڈیٹ کریں** دبائیں، جو ہوا وہ چنیں اور اگلی کال کی تاریخ رکھیں (زیادہ سے زیادہ **30 دن** آگے)۔ ہر لیڈ پر **3 فالو اپ** ہیں؛ تیسرے کے بعد لیڈ آگے بڑھائیں ورنہ ایڈمن فیصلہ کرے گا۔',
      '• **بند کرنے کے لیے ایڈمن کی منظوری چاہیے۔** وجہ لکھیں (کم از کم 10 حروف)۔ منظوری تک لیڈ کھلی رہتی ہے۔ منظوری نہ ملے تو کارڈ پر نوٹ آئے گا کہ دوبارہ کال کریں۔',
      '• دفتر کی دی ہوئی تفصیل (نام، فون، ای میل، جنس، ذریعہ) لاک ہے۔ خالی خانہ آپ بھر سکتے ہیں۔ نوٹس میں اضافہ کر سکتے ہیں، مٹا نہیں سکتے۔',
    ]),
    GuideSection(title: 'مرحلہ 1: کلائنٹ شامل کریں', paragraphs: [
      '**نیا کلائنٹ شامل کریں** دبائیں اور نام، فون نمبر اور جنس لکھیں۔ کلائنٹ آپ کو مل جائے گا۔',
      '**ایک شخص کی ایک ہی لیڈ۔** اگر نمبر یا ای میل پہلے سے کسی لیڈ پر ہو تو ایپ نہیں مانتی اور وہ لیڈ دکھاتی ہے (نمبر، اسٹیٹس اور کونسلر)۔ دوسری بنانے کی بجائے وہی لیڈ کھولیں۔ اگر وہ کسی اور کونسلر کے پاس ہو تو ایڈمن سے کہیں۔',
    ]),
    GuideSection(title: 'مرحلہ 2: نکاح پروفائل بنائیں', paragraphs: [
      'کلائنٹ کے کارڈ یا صفحے پر **پروفائل بنائیں** دبائیں (ادھوری ہو تو **پروفائل مکمل کریں**)۔ ہر حصہ بھر کر **محفوظ کریں اور آگے** دبائیں؛ ہر حصہ خود محفوظ ہو جاتا ہے۔',
      'کلائنٹ کو **اسی کے نمبر** سے رجسٹر کریں جو لیڈ میں ہے۔ اگر اس نمبر پر اس کا سلامتی اکاؤنٹ پہلے سے ہو تو ایپ وہی اکاؤنٹ (اور اس کی پروفائل، اگر ہو) استعمال کرتی ہے، "پہلے سے رجسٹرڈ" نہیں کہتی۔ اگر نمبر کسی اور کے اکاؤنٹ پر ہو تو ایپ اس کا نام بتاتی ہے: ایڈمن سے کہیں۔',
      'نئے اکاؤنٹ کا لاگ اِن پاس ورڈ آخر میں نظر آتا ہے۔ اسے کاپی کر کے کلائنٹ کو بھیجیں۔',
    ]),
    GuideSection(title: 'مرحلہ 3: تصدیق اور فیس', paragraphs: [
      'رشتے کا کام شروع ہونے سے پہلے ہر ممبر کی تصدیق ضروری ہے۔',
      '• تصدیقی فیس آپ خود لے سکتے ہیں: کلائنٹ کے صفحے پر **فیس کی رسید اپ لوڈ کریں** دبائیں، جاز کیش یا بینک چنیں اور رسید کی صاف تصویر لگائیں (TID اختیاری ہے)۔',
      '• **کسٹمر سروس (CR) رسید چیک کرتی ہے**، پھر **ایڈمن ادائیگی کی تصدیق کر کے پروفائل تصدیق شدہ کرتا ہے**۔ آپ خود تصدیق نہیں کر سکتے۔',
      '• جب تک فیس یا چیک باقی ہو، کلائنٹ نارنجی (**تصدیق باقی**) رہتا ہے اور اس کی شارٹ لسٹ اور تجاویز بند رہتی ہیں۔ اگر اپ لوڈ کا بٹن نظر نہ آئے تو **نمائندے کو بتائیں** دبائیں۔',
      '• جو کلائنٹ سلامتی کی طرف سے آئیں وہ پہلے سے سبز (**تصدیق شدہ**) ہو سکتے ہیں: انہیں کال کریں، پسند پوچھیں اور پیکج بتائیں۔',
    ]),
    GuideSection(title: 'مرحلہ 4: رشتے کی پسند لکھیں', paragraphs: [
      'کلائنٹ کے خلاصہ میں **رشتے کی پسند** کھولیں: عمر، شہر، مسلک، تعلیم، ازدواجی حیثیت، آمدنی اور دیگر پسند۔ صرف وہی لکھیں جو کلائنٹ نے بتایا۔',
      'یہ کلائنٹ کو نظر نہیں آتا۔ شارٹ لسٹ کی تلاش اور رشتے اسی سے فلٹر ہوتے ہیں۔',
    ]),
    GuideSection(title: 'مرحلہ 5: شارٹ لسٹ اور تجاویز', paragraphs: [
      '**شارٹ لسٹ** ٹیب میں **+ شارٹ لسٹ میں شامل کریں** دبائیں۔ آپ کی محفوظ پسند کے فلٹر پہلے سے لگے ہوتے ہیں۔',
      '• **واٹس ایپ پر شیئر کریں** صرف محفوظ تفصیل کاپی کرتا ہے (عمر، شہر، مسلک، تعلیم، پیشہ، ازدواجی حیثیت، قد)۔',
      '• کلائنٹ کو رشتہ پسند آئے تو **حتمی قرار دیں**: رشتہ 7 دن کے فالو اپ کے ساتھ **تجاویز** میں چلا جاتا ہے۔',
      '**تجاویز** میں گروپ بنا کر بھیج سکتے ہیں (ایک گروپ میں 5 تک)۔ کلائنٹ ہاں کہے تو اوپر **💍 حتمی رشتہ** کارڈ آ جاتا ہے۔',
      '**رشتے** میں صرف وہ امیدوار نظر آتے ہیں جو آپ کے کسی تصدیق شدہ کلائنٹ کی پسند سے ملتے ہوں۔ **دلچسپیاں** میں وہ لوگ ہیں جنہوں نے آپ کے کلائنٹ کی پروفائل پسند کی: کلائنٹ سے پوچھ کر قبول یا رد کریں۔',
    ]),
    GuideSection(title: 'مرحلہ 6: پیکج بیچیں', paragraphs: [
      'کلائنٹ کی تصدیق ہو جائے تو اسے پیکج بتائیں اور **پیکج منتخب کریں** دبائیں۔ ادائیگی آپ کو ملی ہو تو رسید لگائیں۔ ادائیگی کی تصدیق صرف ایڈمن کرتا ہے۔',
      'آپ کا کوالٹی سکور اور لیول بکنے والے پیکجز سے بنتا ہے۔',
    ]),
    GuideSection(title: 'رابطہ رکھنا', paragraphs: [
      'ہر کلائنٹ کے صفحے پر **پیغامات** ٹیب ہے، نگرانی والی چیٹ جو کلائنٹ اپنی ممبر ایپ میں دیکھتا ہے۔ اگر کلائنٹ ایپ استعمال نہیں کرتا (خلاصہ پر ایپ سرگرمی کا نشان دیکھیں) تو کال / واٹس ایپ بٹن استعمال کریں۔',
      'ہر کام کلائنٹ کی **سرگرمی کی ٹائم لائن** میں لکھا جاتا ہے، تاکہ اس کی پوری کہانی ایک نظر میں مل جائے۔',
    ]),
    GuideSection(title: 'آپ کا لیول اور کارکردگی', paragraphs: [
      'اپنی تصویر پر دبائیں یا **میری کارکردگی** کھولیں: کوالٹی سکور اور اگلے لیول کے لیے کیا باقی ہے۔ لیول خود بڑھتا ہے، اور اونچے لیول پر ہر فروخت پر زیادہ کمیشن ملتا ہے۔',
    ]),
    GuideSection(title: 'آپ کی رسائی سے باہر', paragraphs: [
      'پروفائل منظور کرنا، تصدیقی یا پیکج کی ادائیگی کی **تصدیق**، منظوری کے بغیر لیڈ بند کرنا، دوہری لیڈز ملانا، شناختی کارڈ یا کلائنٹ کا پورا نمبر دیکھنا: یہ ایڈمن کے کام ہیں۔ ضرورت ہو تو ایڈمن سے کہیں۔',
    ]),
    GuideSection(title: 'فوری چیک لسٹ', paragraphs: [
      '• کام شروع ← **آن لائن** دبائیں۔',
      '• سب سے پہلے **آج کی کالز**، پھر **آج ملی** دیکھیں۔',
      '• ہر کال کے بعد ← **کال ہو گئی؟ اپ ڈیٹ کریں** اور اگلی تاریخ۔',
      '• نیا شخص ← **نیا کلائنٹ شامل کریں** (یا **💍 نیا نکاح پروفائل**)۔ پہلے سے لیڈ ہو؟ وہی کھولیں۔',
      '• کارڈ پر پروفائل بنائیں ← کلائنٹ کے اپنے نمبر سے بنائیں۔',
      '• فیس مل گئی ← **فیس کی رسید اپ لوڈ کریں** (صاف تصویر کافی ہے)۔ CR چیک کرے گی، ایڈمن تصدیق کرے گا۔',
      '• تصدیق ہو گئی ← پسند، شارٹ لسٹ، **حتمی قرار دیں**، پیکج۔',
      '• لیڈ بند کرنی ہو ← وجہ لکھیں؛ ایڈمن منظوری دے گا۔',
      '• دن ختم ← **آف لائن** دبائیں۔',
    ]),
  ];
}
