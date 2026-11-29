import '../../guide/domain/guide_content.dart';

// Trainee-access addendum (15/16 Nov 2026) — the full "working a client A to
// Z" training material the owner wrote out, kept here (not server-fetched)
// for the same reason the existing /guide screen's content is local Dart:
// it rarely changes and the app already has a proven bilingual-markup
// renderer for exactly this shape (GuideSectionCard). This is deliberately
// a SEPARATE screen from /guide — that one is "how to use this app's
// screens" for an already-working counselor; this one is "how the whole
// client-to-proposal process works," read before the in-app assessment.
class TrainingGuideContent {
  static List<GuideSection> forLocale(String languageCode) => languageCode == 'ur' ? _ur : _en;

  static const _en = <GuideSection>[
    GuideSection(title: '1. Lead Creation', paragraphs: [
      'A Lead is anyone who wants our matchmaking service or has contacted us — through Facebook, Instagram, WhatsApp, the website, a phone call, or a referral from someone else.',
      'A lead can be created two ways:',
      '• **Admin creates it** — from any source, and can leave it Unassigned for now.',
      '• **You create it yourself** — if a client contacts you directly, you create their lead from your own app.',
      'Important: a lead you create yourself always stays yours. No other counselor can take it, and admin cannot move it to anyone else either.',
    ]),
    GuideSection(title: '2. Lead Assignment', paragraphs: [
      'Say Sallaamti has 20 new leads from one city, not yet assigned to anyone. Admin can distribute these by city to different counselors.',
      'This isn\'t open to every counselor — only active counselors whose stage is Training, Assessed, Probation, or Certified are eligible for new leads.',
      'When admin assigns a batch, every counselor involved gets an app notification.',
    ]),
    GuideSection(title: '3. Contact & Follow-up (Status)', paragraphs: [
      "For your OWN clients (leads you created), the real work starts here — contact the client, understand their need, guide them. Clients assigned to you by the representative arrive already contacted, registered and verified, so you start at their preferences (step 6).",
      '• **New** — not worked on yet.',
      '• **Contacted** — you\'ve reached them and started the conversation.',
      '• **Interested** — they want to move forward.',
      '• **Hot** — very serious, wants the service urgently.',
      'Set a next follow-up date — if the client says "I\'ll talk again on Friday," set Friday as the follow-up date.',
      "Important: if a lead's status doesn't change for 5 days, it goes back to the Unassigned pool — so nothing sits untouched. A lead you created yourself is never swept this way.",
    ]),
    GuideSection(title: '4. Registration', paragraphs: [
      "Register your own clients with the registration form in your app (it creates their account). The client can also register on their own phone — if the number matches an existing lead, the system links it automatically.",
      "After registration the client is NOT ready yet: customer service still has to verify them (next step).",
    ]),
    GuideSection(title: '5. Verification — Done by Customer Service', paragraphs: [
      "You do not verify clients or take the verification fee. Customer service (the verification representative, 0339 111 4962) calls the client, verifies them and takes the fee.",
      "Until then the client shows an orange **Verification pending** marker and their Shortlist and Proposals are locked — don't work them yet. Press **Tell representative** on their page to ask customer service to verify them quickly.",
      "Once verified (and the fee confirmed), the marker turns green — **Verified, start work** — and the profile shows the **Trusted** badge.",
    ]),
    GuideSection(title: '6. Requirements', paragraphs: [
      "Call your client and ask what kind of rishta they're looking for — age range, city, sect, education, marital status, income, etc. — and record it under **Match preferences** on their Overview.",
      'This helps Browse filter candidates to match, and helps the system calculate a Match Score for you.',
      'Filling this in isn\'t mandatory, but it genuinely helps give the client faster, better results.',
    ]),
    GuideSection(title: '7. Package', paragraphs: [
      "Tell the verified client about the packages, agree on one, and take the package payment. Select the package on their Overview and attach the payment receipt — admin gives the final confirmation.",
      "Packages are your main job: your Quality Score and level are built from the packages you sell.",
      "Consent no longer needs a separate step — the system records it automatically when you start sending proposals.",
    ]),
    GuideSection(title: '8. Browse & Shortlist', paragraphs: [
      "Once your client is verified, has preferences saved and has a package — it's time to find matches using Browse. You can also look a profile up directly by its Profile #.",
      'Important rule: you can only Browse candidates of the opposite gender to your client. This cannot be changed or bypassed.',
      'Add good matches to the Shortlist — this is only your own working list; nothing has been sent to the client yet. Each candidate shows its verification status: **Trusted**, **Pending**, or **Incomplete** — use this to judge who to send forward.',
    ]),
    GuideSection(title: '9. Proposal Batch', paragraphs: [
      'Remember: adding someone to the Shortlist and actually sending a proposal to the client are two different things.',
      'Build a Proposal Batch from Browse or Shortlist candidates — up to 5 candidates per batch.',
      'The system checks your client\'s package proposal limit before you can Send. Once sent, the client gets a push notification and the proposals have genuinely reached them.',
    ]),
    GuideSection(title: '10. Client Response', paragraphs: [
      'The client sees each candidate\'s profile in their own app and responds: **Interested**, **Not Interested**, or **Maybe**.',
      'The moment a client marks someone Interested, the system automatically creates a normal interest — it then moves forward exactly like any client browsing and liking someone themselves.',
    ]),
    GuideSection(title: '11. Mutual Match', paragraphs: [
      'A client being Interested doesn\'t mean the rishta is settled — the other side\'s real consent is needed too. They see the same interest in their own app and accept or decline it themselves.',
      'You can help by following up with the other side — but to actually contact them, you must send admin a Request Contact, which admin approves.',
      'Once both sides accept, the system creates a Mutual Match and starts the contact-exchange process.',
      'Important: you can never force an acceptance on anyone\'s behalf, and you can never create a Mutual Match yourself — that\'s the normal interest system\'s job alone.',
    ]),
    GuideSection(title: '12. Audit Trail', paragraphs: [
      "Every meaningful action on a client is recorded automatically — when the lead was created, who it was assigned to, when contacted, when registered, when verified, preferences saved, package confirmed, who was shortlisted, when proposals were sent, how the client responded, and when a Mutual Match formed.",
      'All of this lives in one place — the client\'s Timeline — so both you and admin can always see exactly what\'s been done and what\'s next.',
    ]),
    GuideSection(title: '13. Commission', paragraphs: [
      "Your commission is calculated automatically from confirmed packages — never something you type in yourself. Higher levels earn a higher rate on every package.",
      'Do every client\'s work properly and completely, through every stage, so your commission is recorded correctly.',
    ]),
    GuideSection(title: 'A Complete Example — Sarah\'s Journey', paragraphs: [
      'Sarah wants to find a rishta for herself. Here is her entire journey through the system, start to finish:',
      '• **Lead Creation** — Sarah reaches Sallaamti through Facebook, or contacts a counselor directly. Her lead is created.',
      '• **Assignment** — if she came in through Sallaamti directly, admin assigns her lead to an eligible counselor.',
      '• **Follow-up** — the counselor talks to Sarah, learns what she\'s looking for, and sets a follow-up date if needed.',
      '• **Registration** — Sarah\'s account gets created on Sallaamti and linked to her lead.',
      "• **Verification** — customer service calls Sarah, verifies her and takes the verification fee; her profile then shows the Trusted badge.",
      '• **Requirements** — the counselor records what Sarah is looking for: age, city, education, and so on.',
      "• **Package** — the counselor explains the packages, Sarah picks one and pays; admin confirms it.",
      '• **Browse / Shortlist** — the counselor looks through male candidates and shortlists up to 5 good matches.',
      '• **Proposal Batch** — the counselor sends the shortlisted candidates to Sarah as a batch.',
      '• **Client Response** — Sarah marks the ones she likes as Interested.',
      '• **Mutual Match** — the candidate she liked also accepts her from their side — now both sides have a Mutual Match and the contact-exchange process begins.',
      'That\'s the complete journey of one client in the Sallaamti app, from the very first contact to a Mutual Match.',
    ]),
    GuideSection(title: 'Final Reminders for Every Nikah Counselor', paragraphs: [
      '• Give every lead real attention and follow up on time.',
      '• Never leave a lead 5 days without a status update.',
      '• A lead you created yourself always stays yours.',
      '• Record the client\'s requirements accurately.',
      "• Customer service verifies clients — you sell packages.",
      "• Never work an orange (Verification pending) client — press Tell representative instead.",
      '• Only Browse the opposite gender.',
      '• A batch is capped at 5 candidates.',
      '• Shortlisting someone is not the same as sending them a proposal.',
      '• A candidate being Interested is not the same as a Mutual Match — real acceptance is needed from both sides.',
      'Our goal isn\'t just finding rishtas — it\'s guiding every client responsibly, honestly, and attentively toward a better future for two families, insha\'Allah.',
    ]),
  ];

  static const _ur = <GuideSection>[
    GuideSection(title: '1۔ لیڈ بنانا', paragraphs: [
      'لیڈ کا مطلب ہے ایسا شخص جو ہماری سروس حاصل کرنا چاہتا ہے یا جس نے ہم سے رابطہ کیا ہے — فیس بک، انسٹاگرام، واٹس ایپ، ویب سائٹ، فون کال، یا کسی کے ریفر کرنے سے۔',
      'لیڈ دو طریقوں سے بن سکتی ہے:',
      '• **ایڈمن بنائے** — کسی بھی ذریعے سے، اور فی الحال Unassigned رکھ سکتا ہے۔',
      '• **آپ خود بنائیں** — اگر کوئی کلائنٹ براہ راست آپ سے رابطہ کرے تو آپ خود اپنی ایپ سے اس کی لیڈ بنا سکتے ہیں۔',
      'یاد رکھیں: جو لیڈ آپ خود بناتے ہیں وہ ہمیشہ آپ کی ہی رہتی ہے۔ نہ کوئی دوسرا کاؤنسلر لے سکتا ہے، نہ ایڈمن کسی اور کو منتقل کر سکتا ہے۔',
    ]),
    GuideSection(title: '2۔ لیڈ کی تقسیم', paragraphs: [
      'فرض کریں سلامتی کے پاس ایک شہر سے 20 نئی لیڈز ہیں جو ابھی کسی کو تفویض نہیں ہوئیں۔ ایڈمن انہیں شہر کے حساب سے مختلف کاؤنسلرز میں تقسیم کر سکتا ہے۔',
      'یہ سہولت ہر کاؤنسلر کے لیے نہیں — صرف وہ ایکٹو کاؤنسلرز جن کا اسٹیج Training، Assessed، Probation یا Certified ہو، نئی لیڈز کے اہل ہیں۔',
      'جیسے ہی ایڈمن بیچ تقسیم کرتا ہے، متعلقہ کاؤنسلرز کو ایپ نوٹیفکیشن ملتا ہے۔',
    ]),
    GuideSection(title: '3۔ رابطہ اور فالو اپ (اسٹیٹس)', paragraphs: [
      "اپنے خود بنائے ہوئے کلائنٹس کے لیے اصل کام یہاں سے شروع ہوتا ہے — کلائنٹ سے رابطہ کریں، ان کی ضرورت سمجھیں، رہنمائی کریں۔ نمائندے کی طرف سے دیے گئے کلائنٹس پہلے سے رابطہ شدہ، رجسٹرڈ اور تصدیق شدہ آتے ہیں، اس لیے ان کا کام پسند (مرحلہ 6) سے شروع ہوتا ہے۔",
      '• **New** — ابھی کام شروع نہیں ہوا۔',
      '• **Contacted** — رابطہ ہو چکا، بات چیت شروع۔',
      '• **Interested** — آگے بڑھنا چاہتے ہیں۔',
      '• **Hot** — بہت سنجیدہ، فوری سروس چاہتے ہیں۔',
      'اگلی فالو اپ تاریخ مقرر کریں — اگر کلائنٹ کہے "جمعہ کو بات کروں گا" تو جمعہ مقرر کر دیں۔',
      'یاد رکھیں: اگر 5 دن تک اسٹیٹس تبدیل نہ ہو تو لیڈ واپس Unassigned pool میں چلی جاتی ہے — تاکہ کوئی لیڈ بغیر توجہ کے نہ رہے۔ آپ کی خود بنائی لیڈ اس اصول سے مستثنیٰ ہے۔',
    ]),
    GuideSection(title: '4۔ رجسٹریشن', paragraphs: [
      "اپنے کلائنٹس کو اپنی ایپ کے رجسٹریشن فارم سے رجسٹر کریں (اس سے ان کا اکاؤنٹ بن جاتا ہے)۔ کلائنٹ خود بھی اپنے فون سے رجسٹر کر سکتا ہے — نمبر کسی لیڈ سے ملے تو سسٹم خود لنک کر دیتا ہے۔",
      "رجسٹریشن کے بعد کلائنٹ ابھی تیار نہیں: کسٹمر سروس کو ابھی اس کی تصدیق کرنی ہے (اگلا مرحلہ)۔",
    ]),
    GuideSection(title: '5۔ تصدیق — کسٹمر سروس کرتی ہے', paragraphs: [
      "آپ کلائنٹ کی تصدیق نہیں کرتے اور نہ تصدیقی فیس لیتے ہیں۔ کسٹمر سروس (تصدیق کا نمائندہ، 0339 111 4962) کلائنٹ کو فون کر کے تصدیق کرتی ہے اور فیس لیتی ہے۔",
      "تب تک کلائنٹ پر نارنجی **تصدیق باقی** کا نشان ہوتا ہے اور اس کی شارٹ لسٹ اور تجاویز بند رہتی ہیں — ابھی اس پر کام نہ کریں۔ جلدی کے لیے اس کے صفحے پر **نمائندے کو بتائیں** دبائیں۔",
      "تصدیق (اور فیس کی تصدیق) کے بعد نشان سبز ہو جاتا ہے — **تصدیق شدہ، کام شروع کریں** — اور پروفائل پر **Trusted** بیج آ جاتا ہے۔",
    ]),
    GuideSection(title: '6۔ Requirements', paragraphs: [
      "کلائنٹ کو فون کر کے پوچھیں وہ کیسا رشتہ چاہتے ہیں — عمر، شہر، مسلک، تعلیم، ازدواجی حیثیت، آمدنی وغیرہ — اور ان کے خلاصہ میں **رشتے کی پسند** میں درج کریں۔",
      'یہ Browse کے نتائج فلٹر کرنے اور Match Score نکالنے میں مدد دیتا ہے۔',
      'بھرنا لازمی نہیں، لیکن بہتر اور جلد نتائج کے لیے بہت مفید ہے۔',
    ]),
    GuideSection(title: '7۔ پیکج', paragraphs: [
      "تصدیق شدہ کلائنٹ کو پیکج بتائیں، ایک پر اتفاق کریں اور پیکج کی رقم لیں۔ ان کے خلاصہ میں پیکج منتخب کریں اور ادائیگی کی رسید لگائیں — آخری تصدیق ایڈمن کرتا ہے۔",
      "پیکج ہی آپ کا اصل کام ہے: آپ کا کوالٹی سکور اور لیول بکنے والے پیکجز سے بنتا ہے۔",
      "رضامندی کا اب الگ مرحلہ نہیں — جب آپ تجاویز بھیجنا شروع کرتے ہیں تو سسٹم خود ریکارڈ کر لیتا ہے۔",
    ]),
    GuideSection(title: '8۔ Browse اور Shortlist', paragraphs: [
      "کلائنٹ تصدیق شدہ ہو، پسند بھری ہو اور پیکج لے لیا ہو تو Browse سے رشتے تلاش کرنے کا وقت ہے۔ آپ پروفائل نمبر سے بھی سیدھا کوئی پروفائل ڈھونڈ سکتے ہیں۔",
      'اہم اصول: آپ صرف اپنے کلائنٹ کی مخالف جنس کے امیدوار براؤز کر سکتے ہیں۔ یہ تبدیل یا بائی پاس نہیں ہو سکتا۔',
      'اچھے امیدواروں کو Shortlist میں شامل کریں — یہ صرف آپ کی اپنی ورکنگ لسٹ ہے، ابھی کچھ کلائنٹ کو نہیں بھیجا گیا۔ ہر امیدوار پر Trusted، Pending یا Incomplete کا اسٹیٹس نظر آتا ہے۔',
    ]),
    GuideSection(title: '9۔ Proposal Batch', paragraphs: [
      'یاد رکھیں: Shortlist میں شامل کرنا اور کلائنٹ کو پروپوزل بھیجنا دو الگ چیزیں ہیں۔',
      'Browse یا Shortlist سے Proposal Batch بنائیں — ایک بیچ میں زیادہ سے زیادہ 5 امیدوار۔',
      'بھیجنے سے پہلے سسٹم کلائنٹ کے پیکیج کی پروپوزل لمٹ چیک کرتا ہے۔ بھیجنے کے بعد کلائنٹ کو نوٹیفکیشن ملتا ہے اور پروپوزل واقعی پہنچ جاتے ہیں۔',
    ]),
    GuideSection(title: '10۔ کلائنٹ کا جواب', paragraphs: [
      'کلائنٹ اپنی ایپ میں ہر امیدوار کا پروفائل دیکھ کر جواب دیتا ہے: **Interested**، **Not Interested**، یا **Maybe**۔',
      'جیسے ہی کلائنٹ کسی کو Interested کہتا ہے، سسٹم خودکار ایک عام انٹرسٹ بنا دیتا ہے — پھر یہ بالکل اسی طرح آگے بڑھتا ہے جیسے کوئی خود براؤز کرکے کسی کو پسند کرے۔',
    ]),
    GuideSection(title: '11۔ میوچل میچ', paragraphs: [
      'کسی کلائنٹ کا Interested ہونا رشتہ طے ہونے کے برابر نہیں — دوسری طرف کی اصل رضامندی بھی ضروری ہے۔ وہ بھی اپنی ایپ میں یہی انٹرسٹ دیکھ کر خود قبول یا مسترد کریں گے۔',
      'آپ دوسری طرف سے فالو اپ کرکے مدد کر سکتے ہیں — لیکن براہ راست رابطے کے لیے ایڈمن کو Request Contact بھیجنا ہوگا، جسے ایڈمن منظور کرتا ہے۔',
      'دونوں طرف قبولیت ملنے پر سسٹم Mutual Match بنا دیتا ہے اور رابطے کے تبادلے کا عمل شروع ہوتا ہے۔',
      'یاد رکھیں: آپ کبھی کسی کی طرف سے زبردستی قبولیت نہیں دے سکتے، اور نہ خود Mutual Match بنا سکتے ہیں — یہ صرف عام انٹرسٹ سسٹم کا کام ہے۔',
    ]),
    GuideSection(title: '12۔ Audit Trail', paragraphs: [
      "کلائنٹ پر ہر اہم کام خودکار ریکارڈ ہوتا ہے — لیڈ کب بنی، کسے دی گئی، کب رابطہ ہوا، کب رجسٹرڈ ہوا، کب تصدیق ہوئی، پسند کب بھری، پیکج کب کنفرم ہوا، شارٹ لسٹ کون بنا، تجاویز کب بھیجیں، کلائنٹ نے کیا جواب دیا، اور Mutual Match کب بنا۔",
      'یہ سب کچھ ایک ہی جگہ — کلائنٹ کی Timeline میں — موجود ہے، تاکہ آپ اور ایڈمن ہمیشہ دیکھ سکیں کہ اب تک کیا ہوا اور آگے کیا کرنا ہے۔',
    ]),
    GuideSection(title: '13۔ کمیشن', paragraphs: [
      "آپ کا کمیشن کنفرم شدہ پیکجز سے خودکار حساب ہوتا ہے — کبھی خود لکھ کر درج نہیں کرتے۔ اونچے لیول پر ہر پیکج پر زیادہ شرح ملتی ہے۔",
      'ہر کلائنٹ کا کام مکمل اور صحیح طریقے سے، ہر مرحلے سے گزار کر کریں، تاکہ آپ کا کمیشن درست ریکارڈ ہو۔',
    ]),
    GuideSection(title: 'ایک مکمل مثال — سارہ کا سفر', paragraphs: [
      'سارہ اپنے لیے رشتہ تلاش کرنا چاہتی ہیں۔ یہ ہے ان کا مکمل سفر، شروع سے آخر تک:',
      '• **Lead Creation** — سارہ فیس بک کے ذریعے سلامتی تک پہنچتی ہیں، یا براہ راست کسی کاؤنسلر سے رابطہ کرتی ہیں۔ ان کی لیڈ بن جاتی ہے۔',
      '• **Assignment** — اگر سلامتی سے براہ راست آئی ہیں تو ایڈمن یہ لیڈ کسی اہل کاؤنسلر کو دیتا ہے۔',
      '• **Follow-up** — کاؤنسلر سارہ سے بات کرتا ہے، ان کی ضرورت جانتا ہے، ضرورت پڑے تو فالو اپ تاریخ مقرر کرتا ہے۔',
      '• **Registration** — سارہ کا اکاؤنٹ سلامتی پر بن جاتا ہے اور ان کی لیڈ سے لنک ہو جاتا ہے۔',
      "• **Verification** — کسٹمر سروس سارہ کو فون کر کے تصدیق کرتی ہے اور تصدیقی فیس لیتی ہے؛ پھر پروفائل پر Trusted بیج آ جاتا ہے۔",
      '• **Requirements** — کاؤنسلر سارہ کی پسند درج کرتا ہے: عمر، شہر، تعلیم وغیرہ۔',
      "• **Package** — کاؤنسلر پیکج بتاتا ہے، سارہ ایک پیکج لے کر ادائیگی کرتی ہیں؛ ایڈمن تصدیق کرتا ہے۔",
      '• **Browse / Shortlist** — کاؤنسلر مرد امیدواروں کو دیکھ کر 5 تک اچھے امیدوار شارٹ لسٹ کرتا ہے۔',
      '• **Proposal Batch** — کاؤنسلر شارٹ لسٹ شدہ امیدوار سارہ کو بیچ کی صورت بھیجتا ہے۔',
      '• **Client Response** — سارہ جسے پسند کریں اسے Interested کہتی ہیں۔',
      '• **Mutual Match** — پسند کیا گیا امیدوار بھی اپنی طرف سے قبول کر لیتا ہے — اب دونوں طرف Mutual Match بن جاتا ہے اور رابطے کا تبادلہ شروع ہوتا ہے۔',
      'یہ ہے ایک کلائنٹ کا سلامتی ایپ میں پہلے رابطے سے لے کر Mutual Match تک کا مکمل سفر۔',
    ]),
    GuideSection(title: 'ہر نکاح کاؤنسلر کے لیے آخری یاد دہانی', paragraphs: [
      '• ہر لیڈ کو وقت دیں اور بروقت فالو اپ کریں۔',
      '• کسی لیڈ کو 5 دن بغیر اسٹیٹس اپڈیٹ کے نہ چھوڑیں۔',
      '• جو لیڈ آپ خود بنائیں وہ ہمیشہ آپ کی رہتی ہے۔',
      '• کلائنٹ کی Requirements درست درج کریں۔',
      "• تصدیق کسٹمر سروس کرتی ہے — آپ پیکج بیچتے ہیں۔",
      "• نارنجی (تصدیق باقی) کلائنٹ پر کام نہ کریں — نمائندے کو بتائیں دبائیں۔",
      '• صرف مخالف جنس Browse کریں۔',
      '• بیچ میں زیادہ سے زیادہ 5 امیدوار۔',
      '• شارٹ لسٹ کرنا پروپوزل بھیجنے کے برابر نہیں۔',
      '• کسی کا Interested ہونا Mutual Match کے برابر نہیں — دونوں طرف سے اصل قبولیت ضروری ہے۔',
      'ہمارا مقصد صرف رشتے تلاش کرنا نہیں — ہر کلائنٹ کی ذمہ داری، ایمانداری اور توجہ کے ساتھ رہنمائی کرنا ہے، تاکہ دو خاندان ان شاءاللہ ایک بہتر مستقبل کی طرف بڑھیں۔',
    ]),
  ];
}
