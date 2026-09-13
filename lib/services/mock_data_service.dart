import '../models/models.dart';

class MockDataService {
  // ── Language Detection ───────────────────────────────────────
  static AppLanguage detectLanguage(String input) {
    for (final rune in input.runes) {
      if (rune >= 0x0B80 && rune <= 0x0BFF) return AppLanguage.tamil;
    }
    final msg = input.toLowerCase();
    const tanglish = [
      'enna','eppadi','epadi','yenga','enga','nandri','nanri',
      'vanakkam','vanakam','thervu','velai','neram','varugai',
      'kattanam','katnam','olungu','thurai','pirivu',
    ];
    for (final w in tanglish) {
      if (RegExp(r'\b' + w + r'\b').hasMatch(msg)) return AppLanguage.tamil;
    }
    return AppLanguage.english;
  }

  // ── Welcome Message ─────────────────────────────────────────
  static String getWelcomeMessage([AppLanguage lang = AppLanguage.english]) {
    return "👋 Hi! I'm **Campus AI**, your college assistant.\n\n"
        "I can help you with:\n"
        "• 📋 Regulations & syllabus (R2021 / R2017)\n"
        "• 📊 Attendance rules & shortage help\n"
        "• 🗺️ Campus navigation & block locations\n"
        "• 💼 Placements, internships & career\n"
        "• 🎓 Fees, scholarships & certificates\n"
        "• 🏛️ Department info & contacts\n"
        "• 📄 Bonafide & official documents\n\n"
        "Type in **English or Tamil** — I understand both! 🌐";
  }

  // ── Suggestion Chips ─────────────────────────────────────────
  static List<String> getSuggestedQuestions([AppLanguage lang = AppLanguage.english]) {
    if (lang == AppLanguage.tamil) {
      return [
        'R2021 கல்விமுறை என்ன?',
        'வருகை குறைவு தீர்வு',
        'பொனாஃபைட் எப்படி பெறுவது?',
        'Campus எங்கே உள்ளது?',
        'Placement தகவல்',
        'உதவித்தொகை விவரம்',
      ];
    }
    return [
      'Explain R2021 regulation',
      'My attendance is below 75%',
      'How to get bonafide certificate?',
      'Where is the library?',
      'Placement packages this year',
      'Available scholarships',
    ];
  }

  // ── Main Router ──────────────────────────────────────────────
  static String getMockAIResponse(String userMessage, [AppLanguage? forceLang]) {
    final detected = detectLanguage(userMessage);
    final lang = detected == AppLanguage.tamil
        ? AppLanguage.tamil
        : (forceLang ?? AppLanguage.english);
    final msg = userMessage.toLowerCase();

    // Explicit language overrides
    if (msg.contains('in tamil') || msg.contains('தமிழில்')) {
      return _tamilResponse(userMessage, msg);
    }
    if (msg.contains('in english') || msg.contains('ஆங்கிலத்தில்')) {
      return _englishResponse(userMessage, msg);
    }

    return lang == AppLanguage.tamil
        ? _tamilResponse(userMessage, msg)
        : _englishResponse(userMessage, msg);
  }

  // ════════════════════════════════════════════════════════════
  // ENGLISH RESPONSES
  // ════════════════════════════════════════════════════════════
  static String _englishResponse(String original, String msg) {

    // ── Greetings ──
    if (_has(msg, ['hello','hi','hey','good morning','good afternoon','good evening','start','begin'])) {
      return "👋 Hello! I'm **Campus AI** — your college's intelligent assistant.\n\n"
          "I can answer questions about:\n"
          "• 📋 **Regulations** — R2021, R2017, syllabus, grading\n"
          "• 📊 **Attendance** — shortage, condonation, risk calculator\n"
          "• 🗺️ **Campus** — blocks, labs, library, hostel locations\n"
          "• 💼 **Placements** — companies, packages, training\n"
          "• 🎓 **Fees & Scholarships** — structure, deadlines, eligibility\n"
          "• 📄 **Certificates** — bonafide, course completion, NOC\n"
          "• 🏛️ **Departments** — contacts, HODs, facilities\n\n"
          "What would you like to know? 😊";
    }

    // ── Attendance ──
    if (_has(msg, ['attendance','absent','shortage','condonation','75','percentage','bunk','miss class','skip','leave','sick leave','od','on duty'])) {
      final numMatch = RegExp(r'(\d+)\s*(out of|/)\s*(\d+)').firstMatch(msg);
      if (numMatch != null) {
        final attended = int.tryParse(numMatch.group(1) ?? '') ?? 0;
        final total    = int.tryParse(numMatch.group(3) ?? '') ?? 1;
        final pct      = (attended / total * 100);
        return _attendanceCalculation(attended, total, pct);
      }
      return '📊 **Attendance, Leave & Condonation Policy**\n\n'
          '**Attendance Rules:**\n'
          '• Students must attend all classes without fail\n'
          '• Marked absent if not present when attendance is taken — late comers are NOT granted attendance\n'
          '• Each day has 2 sessions: Session 1 (Hours I, II, III) and Session 2 (Hours IV, V)\n'
          '• Missing even 1 hour in a session counts as **half-day absence**\n'
          '• Percentage is calculated on days attended, not hours\n'
          '• **Minimum 75% attendance** required to write Summative Examinations\n\n'
          '**Leave Application:**\n'
          '• Submit to Principal through HoD, signed by parents (hostel students: Warden\'s signature accepted)\n'
          '• Apply at least 1 day in advance\n'
          '• Emergency leave: same-day application via parents/messenger/WhatsApp to mentor or HoD\n'
          '• Hard copy must be submitted on the day of return\n\n'
          '**Sick Leave:**\n'
          '• Notify via parents/messenger/WhatsApp to mentor or HoD on the day of absence\n'
          '• Hard copy + medical certificate + bills/receipts must be submitted on day of return\n'
          '• Note: a medical certificate does NOT automatically grant attendance or OD\n\n'
          '**Fines for Unapproved Absence:**\n'
          '• ₹5 for half-day, ₹10 for full-day absence\n'
          '• **10 consecutive days absent** → name removed from rolls; readmission needs HoD application + appearance before Committee/Principal with parents + fine (allowed only once per semester)\n\n'
          '**Leave on Other Duty (OD):**\n'
          '• Based on HoD/Coordinator recommendation and Principal\'s approval — for NCC, NSS, Sports, Seminars, intercollegiate events\n'
          '• OD confirmed only after submitting participation certificate immediately after the event\n'
          '• Late OD requests are not entertained\n\n'
          '**Condonation (attendance below 75%):**\n'
          '• Only via committee recommendation + Principal approval\n'
          '• **Not eligible** if shortage is due to absence WITHOUT timely leave applications — must repeat semester\n'
          '• UG: max 2 condonations in 3 years | PG: max 1 in 2 years\n\n'
          '**Condonation Categories:**\n'
          '• **75%+** → Eligible to write exam directly\n'
          '• **70–74.9%** → Pay fine, can write exam\n'
          '• **65–69.9%** → Pay fine, can write exam\n'
          '• **50–64.9%** → Can write exam only in a subsequent semester (max twice)\n'
          '• **Below 50%** → Must redo the semester\n\n'
          '💡 For leave or condonation, contact your **HoD or mentor** directly. Type your attended and total classes (e.g. "32 out of 40") for an instant risk calculation!';
    }

    // ── Code of Conduct ──
    if (_has(msg, ['code of conduct','discipline','dress code','id card','ragging','anti-ragging','anti narcotics','cyber security','mobile phone rule','conduct','rules of college'])) {
      return '📜 **Code of Conduct for Students**\n\n'
          '**General:**\n'
          '• Be courteous, punctual, and maintain dignity with everyone\n'
          '• Wear your College ID card at all times on campus\n'
          '• Maintain silence and decorum everywhere in college\n'
          '• Read notices on notice boards / official email / WhatsApp regularly\n'
          '• No whistling, quarrelling, fighting, eve-teasing, or ragging — strictly unlawful\n'
          '• Circular distribution needs prior Principal approval through HoD\n\n'
          '**Dress Code:**\n'
          '• Simple, clean, and modest attire appropriate for an academic environment\n\n'
          '**Cyber Security:**\n'
          '• Mobile phones restricted in classrooms, labs, and meetings (only with teacher\'s permission for academic/emergency use)\n'
          '• No photos/videos in class, labs, or meetings\n'
          '• Photographing other students without consent is an offense\n'
          '• Posting institution-related content on social media needs Principal\'s approval\n\n'
          '**Anti-Narcotics:**\n'
          '• Alcohol, cigarettes, and drugs are strictly prohibited on campus — this is a legal offense\n'
          '• Report any such activity to the Principal immediately\n\n'
          '**Anti-Ragging:**\n'
          '• Follow UGC regulations and the Tamil Nadu Prohibition of Ragging Act 1997\n'
          '• All students must submit the online anti-ragging undertaking via the UGC portal\n\n'
          '**Violation Consequences:**\n'
          'Principal has the right to levy fines, prevent exam eligibility, withhold results, suspend, expel, or initiate legal action based on committee recommendations.';
    }

    // ── Regulations ──
    if (_has(msg, ['regulation','r2021','r2017','syllabus','scheme','curriculum','grading','cgpa','gpa','credit','semester structure'])) {
      return '📋 **Academic Regulations**\n\n'
          '**R2021 (Current — 2021 batch onwards):**\n'
          '• CGPA-based grading on a **10-point scale**\n'
          '• Minimum **50 marks** to pass each subject\n'
          '• 8-semester structure | Electives from Semester 5\n'
          '• **Mandatory internship** in 6th or 7th semester (minimum 4 weeks)\n'
          '• Final semester project with internal + external viva\n'
          '• **Arrear policy:** Max 2 arrears to attend next semester\n\n'
          '**R2017 (2017–2020 batch):**\n'
          '• Marks-based evaluation (100-point system)\n'
          '• Minimum **50 marks** to pass | Project in 8th semester\n'
          '• No mandatory internship requirement\n\n'
          '**Grading Scale (R2021):**\n'
          '• O (91–100) = 10 pts | A+ (81–90) = 9 | A (71–80) = 8\n'
          '• B+ (61–70) = 7 | B (56–60) = 6 | C (50–55) = 5\n\n'
          '📌 Download the full regulation handbook from your **College Portal** or collect from the Academic Office.';
    }

    // ── Bonafide / Certificates ──
    if (_has(msg, ['bonafide','bona fide','certificate','letter','proof','document','noc','transfer certificate','tc','course completion'])) {
      return '📄 **Official Certificates & Documents**\n\n'
          '**Bonafide Certificate**\n'
          '• Used for: Bank account, bus pass, passport, scholarship, internship\n'
          '• Process: Visit HOD → Academic Office → Fill form → 3 working days\n'
          '• Bring: College ID card | Ensure zero fee dues\n'
          '• 📍 Admin Block, Ground Floor | 9 AM–4 PM (Mon–Fri)\n\n'
          '**Course Completion Certificate**\n'
          '• Issued after final semester results are declared\n'
          '• Collect from Academic Section with original mark sheets\n\n'
          '**NOC (No Objection Certificate)**\n'
          '• Required for: Higher studies abroad, job joining, inter-college transfer\n'
          '• Apply through HOD → Principal approval → 5 working days\n\n'
          '**Transfer Certificate (TC)**\n'
          '• Required when leaving the institution\n'
          '• Clear all dues → Library return → HOD sign → Principal → 7 days\n\n'
          '💡 All certificates require your **Student ID** and **no pending dues**.';
    }

    // ── Placement ──
    if (_has(msg, ['placement','job','career','recruit','package','company','lpa','salary','offer','campus drive','tnp','t&p','training'])) {
      return '💼 **Placements & Career**\n\n'
          '**2024 Placement Highlights:**\n'
          '• 🏢 Companies visited: **85+**\n'
          '• 👨‍🎓 Students placed: **920 / 1,100** (83.6%)\n'
          '• 🏆 Highest package: **₹18 LPA** (Zoho)\n'
          '• 📈 Average package: **₹5.2 LPA**\n'
          '• 💰 Median package: **₹4.0 LPA**\n\n'
          '**Top Recruiters:** TCS, Infosys, Wipro, Zoho, HCL, Cognizant, Hexaware, Capgemini, KGISL\n\n'
          '**Core Companies (High package):** Zoho, PayPal, Amazon, Samsung R&D\n\n'
          '**Training Program (from 3rd year):**\n'
          '• Aptitude, Reasoning & Verbal\n'
          '• Technical Interview Prep (DSA, OS, DBMS, Networks)\n'
          '• Communication & Soft Skills\n'
          '• Mock Interviews & Group Discussion\n'
          '• Resume Building & LinkedIn Profile\n\n'
          '📍 **T&P Cell:** Admin Block, 2nd Floor | Ext. 105\n'
          '🕐 Mon–Fri: 9 AM – 5 PM';
    }

    // ── Campus Navigation ──
    if (_has(msg, ['campus','block','library','canteen','hostel','lab','navigate','where is','location','find','gym','sports','ground','medical','dispensary','atm','parking','seminar','auditorium','gate'])) {
      return '🗺️ **Campus Navigation Guide**\n\n'
          '**Academic Blocks:**\n'
          '• 🏛️ **A Block** — CSE & IT (Floors 1–3) | Near main gate\n'
          '• 🔬 **B Block** — ECE & EEE | Central campus\n'
          '• ⚙️ **C Block** — Mech & Civil | Behind B Block\n'
          '• 🏢 **Admin Block** — Principal, Academic, Exam Cell, T&P\n'
          '• 🔭 **Science Block** — Physics, Chemistry, Maths labs\n\n'
          '**Facilities & Locations:**\n'
          '• 📚 **Library** — Near Admin Block | 8 AM–6 PM | 50,000+ books + e-resources\n'
          '• 🍽️ **Canteen** — Ground floor, B Block side | 8 AM–5 PM\n'
          '• 🏠 **Boys Hostel** — North campus | Warden: Ext. 201\n'
          '• 🏠 **Girls Hostel** — South campus | Warden: Ext. 202\n'
          '• 🏥 **Medical Room** — Near main gate | Ext. 115 | 9 AM–5 PM\n'
          '• 🏋️ **Gym** — Sports Complex, Ground Floor\n'
          '• 🏏 **Sports Ground** — Behind C Block\n'
          '• 🎓 **Seminar Hall** — B Block, Ground Floor | 300 seats\n'
          '• 🏟️ **Auditorium** — Admin Block, 3rd Floor | 800 seats\n'
          '• 🏧 **ATM** — Near college main gate\n'
          '• 🚗 **Parking** — East entrance\n\n'
          '📍 Check the **campus map board** at the main entrance for the full layout.';
    }

    // ── Department Info ──
    if (_has(msg, ['department','dept','hod','head of department','cse','ece','eee','mech','civil','it','mba','mca','bca','bsc','faculty','staff','professor','lecturer'])) {
      return '🏛️ **Departments & Contacts**\n\n'
          '**Engineering (B.E / B.Tech — 4 years):**\n'
          '• 💻 **CSE** — Computer Science & Engineering | A Block\n'
          '• 🌐 **IT** — Information Technology | A Block\n'
          '• 📡 **ECE** — Electronics & Communication | B Block\n'
          '• ⚡ **EEE** — Electrical & Electronics | B Block\n'
          '• ⚙️ **Mech** — Mechanical Engineering | C Block\n'
          '• 🏗️ **Civil** — Civil Engineering | C Block\n\n'
          '**Postgraduate:**\n'
          '• M.E (various specializations) | MBA (2 years) | MCA (2 years)\n\n'
          '**Science & Arts:**\n'
          '• B.Sc — Physics, Chemistry, Mathematics, CS\n'
          '• BCA, BBA, B.Com\n\n'
          '**Key Contacts:**\n'
          '• Principal: Ext. 100 | Academic Section: Ext. 101\n'
          '• Exam Cell: Ext. 103 | T&P Cell: Ext. 105\n'
          '• Library: Ext. 110 | Medical: Ext. 115\n'
          '• 📧 admin@college.edu.in\n'
          '🌐 student.college.edu.in';
    }

    // ── Fees ──
    if (_has(msg, ['fee','fees','payment','cost','tuition','pay','challan','demand draft','online payment','due'])) {
      return '💰 **Fee Structure (2024–25)**\n\n'
          '**Tuition Fees (per year):**\n'
          '• B.E / B.Tech: **₹65,000**\n'
          '• M.E / M.Tech: **₹55,000**\n'
          '• MBA: **₹80,000**\n'
          '• MCA: **₹60,000**\n'
          '• B.Sc: **₹28,000**\n'
          '• BBA / BCA: **₹35,000**\n\n'
          '**Other Fees:**\n'
          '• Hostel (per year): ₹45,000 (with mess)\n'
          '• Bus Pass (per semester): ₹4,000–₹8,000 (distance-based)\n'
          '• Exam Fee (per semester): ₹850\n\n'
          '**Payment Methods:**\n'
          '• Online: Student Portal → Fee Payment\n'
          '• Offline: DD in favour of "The Principal, [College Name]"\n'
          '• UPI / Net Banking accepted at Finance Office\n\n'
          '⚠️ Late payment incurs ₹100/day fine after due date.\n'
          '📍 Finance Office: Admin Block, Ground Floor | 10 AM–3 PM';
    }

    // ── Scholarships ──
    if (_has(msg, ['scholarship','financial aid','concession','waiver','free','sc','st','bc','mbc','minority','sports quota','merit','stipend'])) {
      return '🎓 **Scholarships & Financial Aid (2024–25)**\n\n'
          '**Government Scholarships:**\n'
          '• **SC/ST** — 100% tuition fee waiver + ₹1,000/month stipend\n'
          '• **BC/MBC** — 50–75% fee concession\n'
          '• **Minority** — ₹30,000/year for eligible students\n'
          '• **OBC (Central)** — Up to ₹10,000/year\n\n'
          '**College Scholarships:**\n'
          '• **Merit** — 85%+ in board exams: ₹15,000/year\n'
          '• **Sports Quota** — National/state level athletes: Fee waiver\n'
          '• **First Rank** — ₹5,000 per semester\n\n'
          '**External Scholarships:**\n'
          '• AICTE Pragati (girls): ₹50,000/year\n'
          '• Post-Matric Scholarship (state): varies\n\n'
          '**How to Apply:**\n'
          '1. Visit Admin Office or **National Scholarship Portal (NSP)**\n'
          '2. Upload: income certificate, community certificate, mark sheets\n'
          '3. Get HOD & Principal signature\n\n'
          '📅 **Deadline: September 30 every year**\n'
          '📍 Scholarship Cell: Admin Block, Room 104';
    }

    // ── Exams ──
    if (_has(msg, ['exam','internal','ia','assessment','hall ticket','result','model','arrear','revaluation','supplementary','grade','mark','score'])) {
      return '📅 **Exam Information**\n\n'
          '**Schedule (Odd Semester):**\n'
          '• Internal Assessment 1: **August 15–20**\n'
          '• Internal Assessment 2: **October 10–15**\n'
          '• Model Exam: **November 10–15**\n'
          '• Semester End Exams: **November 18 onwards**\n\n'
          '**Eligibility:**\n'
          '• Minimum **75% attendance** required to write exams\n'
          '• No pending dues / disciplinary action\n\n'
          '**Hall Tickets:**\n'
          '• Released 1 week before via Student Portal\n'
          '• Download → print → bring with college ID\n\n'
          '**Results & Revaluation:**\n'
          '• Results: Within 45 days on University Portal\n'
          '• Photocopy request: Within 15 days of result\n'
          '• Revaluation: Within 30 days of result | Fee: ₹400/subject\n\n'
          '**Arrear Policy:**\n'
          '• Can carry max **2 arrears** to the next semester\n'
          '• Arrear exam: During subsequent semester end exams';
    }

    // ── Timings ──
    if (_has(msg, ['timing','time','hours','open','close','when','schedule','working hours','office hours','college hours'])) {
      return '🕐 **College Timings**\n\n'
          '**Academic Hours:**\n'
          '• Morning Shift: **8:00 AM – 1:00 PM**\n'
          '• Afternoon Shift: **1:00 PM – 5:30 PM**\n'
          '• Full day: 8:00 AM – 5:30 PM\n\n'
          '**Facilities:**\n'
          '• 📚 Library: 8:00 AM – 6:00 PM (Mon–Sat)\n'
          '• 🍽️ Canteen: 8:00 AM – 5:00 PM\n'
          '• 🏋️ Gym: 6:00 AM – 8:00 AM & 5:30 PM – 8:00 PM\n'
          '• 🏥 Medical Room: 9:00 AM – 5:00 PM\n\n'
          '**Admin Offices:**\n'
          '• 9:00 AM – 5:00 PM (Mon–Sat)\n'
          '• Closed: Sundays & government holidays\n\n'
          '**Hostels:**\n'
          '• Gate closes: 9:00 PM (weekdays) | 10:00 PM (weekends)\n'
          '• Visitors allowed: 10 AM – 5 PM only';
    }

    // ── Internship ──
    if (_has(msg, ['internship','intern','industrial training','project','mini project','final year project','fyp','iat'])) {
      return '🏢 **Internship & Project Guidelines**\n\n'
          '**R2021 Mandatory Internship:**\n'
          '• When: 6th or 7th semester (summer break preferred)\n'
          '• Duration: Minimum **4 weeks** (20 working days)\n'
          '• Where: IT company, core industry, or research lab\n'
          '• Credits: 2 credits (graded Pass/Fail)\n\n'
          '**Documentation Required:**\n'
          '• Offer letter from company\n'
          '• Completion certificate after internship\n'
          '• Internship report (min. 30 pages)\n'
          '• Presentation + viva to department committee\n\n'
          '**Final Year Project:**\n'
          '• Done in teams of 3–4 students\n'
          '• Phases: Abstract → Review 1 → Review 2 → Final demo\n'
          '• Internal marks: 60 | External (University): 40\n\n'
          '**Mini Project (3rd year):**\n'
          '• Individual or pairs | Domain: Your specialization\n'
          '• Submit report + CD to department\n\n'
          '💡 Register your internship company with the T&P Cell **before** joining.';
    }

    // ── Voice / App Features ──
    if (_has(msg, ['voice','speak','tamil','language','bilingual','speech','mic','tts','stt'])) {
      return '🎙️ **Voice & Language Features**\n\n'
          'This app supports both **English and Tamil** — spoken and typed.\n\n'
          '**Voice Input:**\n'
          '• Tap the 🎤 mic icon to speak your question\n'
          '• Toggle **EN / தமிழ்** button to switch the voice recognition language\n'
          '• Works offline using your phone\'s built-in speech recognition\n\n'
          '**Voice Output (Text-to-Speech):**\n'
          '• Tap the 🔊 icon below any AI response to hear it read aloud\n'
          '• Automatically switches to Tamil TTS for Tamil responses\n'
          '• Adjust speed in ⚙️ Settings → Voice & Speech\n\n'
          '**Language detection:**\n'
          '• Type in Tamil script → auto responds in Tamil\n'
          '• Type in English → auto responds in English\n'
          '• Force language: add "in Tamil" or "in English" to your query';
    }

    // ── What can you do ──
    if (_has(msg, ['what can you','help me with','features','capabilities','what do you know','tell me about yourself'])) {
      return '🤖 **What I Can Help With**\n\n'
          '**Academic:**\n'
          '• Explain R2021 / R2017 regulations in simple terms\n'
          '• Calculate attendance risk and tell you how many classes to attend\n'
          '• Exam schedules, hall tickets, results, revaluation process\n'
          '• Arrear policies and condonation procedure\n\n'
          '**Campus:**\n'
          '• Location of every block, lab, hostel, canteen, medical room\n'
          '• College timings for all facilities\n'
          '• HOD contacts and department details\n\n'
          '**Career:**\n'
          '• Placement stats, top companies, packages\n'
          '• Internship requirements and documentation\n'
          '• T&P Cell contact and training schedule\n\n'
          '**Financial:**\n'
          '• Fee structure for all programs\n'
          '• Available scholarships and how to apply\n'
          '• Payment methods and deadlines\n\n'
          '**Documents:**\n'
          '• Bonafide certificate, TC, NOC, course completion — all procedures\n\n'
          '💡 Just ask naturally — I\'ll understand!';
    }

    // ── Thank you ──
    if (_has(msg, ['thank','thanks','great','awesome','helpful','perfect','good','nice','cool'])) {
      return "😊 You're welcome! Feel free to ask me anything else about your college.\n\n"
          "💡 **Quick tip:** Try asking about your attendance percentage, placement stats, or how to get a bonafide certificate!";
    }

    // ── Default ──
    return '🤖 I\'m not sure about **"$original"** specifically, but here\'s what I can help with:\n\n'
        '• 📋 **Regulations** — R2021, R2017, grading, credits\n'
        '• 📊 **Attendance** — shortage, condonation, risk calculation\n'
        '• 🗺️ **Campus** — blocks, labs, library, hostel\n'
        '• 💼 **Placements** — companies, packages, training\n'
        '• 🎓 **Fees & Scholarships** — structure, deadlines\n'
        '• 📄 **Certificates** — bonafide, TC, NOC\n'
        '• 🏛️ **Departments** — contacts, facilities\n\n'
        '💡 Try rephrasing your question or ask about any of the topics above!\n'
        'For specific queries, contact your **department office directly**.';
  }

  // ════════════════════════════════════════════════════════════
  // ATTENDANCE CALCULATOR
  // ════════════════════════════════════════════════════════════
  static String _attendanceCalculation(int attended, int total, double pct) {
    final status = pct >= 85 ? '✅ Excellent'
        : pct >= 75 ? '✅ Safe'
        : pct >= 65 ? '⚠️ Warning'
        : pct >= 60 ? '🔴 Danger'
        : '❌ Critical';

    String advice;
    if (pct >= 75) {
      final canMiss = ((attended - 0.75 * total) / 0.75).floor();
      advice = canMiss > 0
          ? 'You can afford to miss **$canMiss more class(es)** and still stay above 75%.'
          : 'You are at the boundary — **do not miss any more classes**.';
    } else {
      final needed = (0.75 * total - attended) / 0.25;
      final toAttend = needed.ceil();
      advice = 'You need to attend the next **$toAttend consecutive classes** without missing any to reach 75%.';
    }

    return '📊 **Attendance Calculation**\n\n'
        '• Classes attended: **$attended**\n'
        '• Total classes: **$total**\n'
        '• Your percentage: **${pct.toStringAsFixed(1)}%**\n'
        '• Status: $status\n\n'
        '**What this means:**\n$advice\n\n'
        '💡 Open the **Attendance Analyzer** (in the menu) for an interactive calculator with sliders!';
  }

  // ════════════════════════════════════════════════════════════
  // TAMIL RESPONSES
  // ════════════════════════════════════════════════════════════
  static String _tamilResponse(String original, String msg) {

    // ── Greetings ──
    if (_has(msg, ['வணக்கம்','ஹலோ','hello','hi','vanakkam','vanakam'])) {
      return '👋 வணக்கம்! நான் **Campus AI** — உங்கள் கல்லூரி உதவியாளர்.\n\n'
          'இந்த தலைப்புகளில் உதவுவேன்:\n'
          '• 📋 கல்விமுறை (R2021 / R2017)\n'
          '• 📊 வருகை குறைவு & condonation\n'
          '• 🗺️ Campus வழிகாட்டி\n'
          '• 💼 வேலை வாய்ப்பு\n'
          '• 🎓 கட்டணம் & உதவித்தொகை\n'
          '• 📄 சான்றிதழ்கள் & ஆவணங்கள்\n\n'
          'ஆங்கிலம் அல்லது தமிழில் கேளுங்கள்! 🌐';
    }

    // ── Attendance ──
    if (_has(msg, ['வருகை','ஆஜர்','குறைவு','attendance','absent','shortage','condonation','varugai','kuraivu','விடுப்பு','leave'])) {
      final numMatch = RegExp(r'(\d+)\s*(இல்|out of|/)\s*(\d+)').firstMatch(msg);
      if (numMatch != null) {
        final attended = int.tryParse(numMatch.group(1) ?? '') ?? 0;
        final total    = int.tryParse(numMatch.group(3) ?? '') ?? 1;
        final pct      = (attended / total * 100);
        return _attendanceCalculation(attended, total, pct);
      }
      return '📊 **வருகை, விடுப்பு மற்றும் Condonation விதிகள்**\n\n'
          '**வருகை விதிகள்:**\n'
          '• அனைத்து வகுப்புகளுக்கும் தவறாமல் வர வேண்டும்\n'
          '• தாமதமாக வருபவர்களுக்கு வருகை வழங்கப்படாது\n'
          '• ஒரு நாளில் 2 அமர்வுகள்: அமர்வு 1 (I,II,III மணி), அமர்வு 2 (IV,V மணி)\n'
          '• ஒரு அமர்வில் 1 மணி நேரம் இல்லாவிட்டாலும் **அரை நாள் இல்லாமை**ஆக கணக்கிடப்படும்\n'
          '• சதவீதம் நாட்களின் அடிப்படையில் கணக்கிடப்படும்\n'
          '• தேர்வு எழுத **குறைந்தபட்சம் 75% வருகை** கட்டாயம்\n\n'
          '**விடுப்பு விண்ணப்பம்:**\n'
          '• பெற்றோர் கையொப்பத்துடன் HoD வழியாக முதல்வரிடம் சமர்ப்பிக்க வேண்டும் (விடுதி மாணவர்கள்: Warden கையொப்பம் ஏற்கப்படும்)\n'
          '• குறைந்தது 1 நாள் முன்னதாக விண்ணப்பிக்க வேண்டும்\n'
          '• அவசரநிலையில் அதே நாளில் பெற்றோர்/WhatsApp வழியாக Mentor அல்லது HoD-க்கு அனுப்பலாம்\n'
          '• திரும்பிய நாளில் hard copy சமர்ப்பிக்க வேண்டும்\n\n'
          '**உடல்நலக் குறைவு விடுப்பு:**\n'
          '• இல்லாத நாளிலேயே பெற்றோர்/WhatsApp வழியாக அறிவிக்க வேண்டும்\n'
          '• திரும்பிய நாளில் மருத்துவ சான்றிதழ் + hard copy சமர்ப்பிக்க வேண்டும்\n'
          '• மருத்துவ சான்றிதழ் இருந்தாலும் வருகை/OD தானாக கிடைக்காது\n\n'
          '**அபராதம்:**\n'
          '• அரை நாள்: ₹5 | முழு நாள்: ₹10\n'
          '• **தொடர்ந்து 10 நாட்கள்** இல்லாமை → பெயர் நீக்கம்; HoD வழியாக விண்ணப்பம் + பெற்றோருடன் Committee முன் ஆஜராக வேண்டும் (பருவத்திற்கு ஒரு முறை மட்டும்)\n\n'
          '**Condonation:**\n'
          '• கமிட்டி பரிந்துரை + முதல்வர் ஒப்புதலின் பேரில் மட்டும்\n'
          '• சரியான நேரத்தில் விடுப்பு விண்ணப்பிக்காமல் இருந்தால் **தகுதி இல்லை** — பருவத்தை மீண்டும் படிக்க வேண்டும்\n'
          '• UG: 3 ஆண்டுகளில் 2 முறை | PG: 2 ஆண்டுகளில் 1 முறை\n\n'
          '**வகைகள்:**\n'
          '• 75%+ → நேரடியாக தேர்வு எழுதலாம்\n'
          '• 70–74.9% / 65–69.9% → அபராதம் செலுத்தி தேர்வு எழுதலாம்\n'
          '• 50–64.9% → அடுத்த பருவத்தில் மட்டும் (அதிகபட்சம் 2 முறை)\n'
          '• 50% கீழ் → பருவத்தை மீண்டும் படிக்க வேண்டும்\n\n'
          '💡 மேலும் விவரங்களுக்கு உங்கள் **HoD அல்லது Mentor**-ஐ தொடர்பு கொள்ளுங்கள்.';
    }

    // ── Code of Conduct ──
    if (_has(msg, ['நடத்தை','ஒழுக்கம்','விதிமுறை','dress code','ragging','id card','conduct','uடை','சீருடை'])) {
      return '📜 **மாணவர் நடத்தை விதிமுறைகள்**\n\n'
          '**பொதுவான விதிகள்:**\n'
          '• அனைவரிடமும் மரியாதையுடனும், நேரம் தவறாமலும் நடந்துகொள்ள வேண்டும்\n'
          '• எப்போதும் College ID அணிய வேண்டும்\n'
          '• கல்லூரி முழுவதும் அமைதி காக்க வேண்டும்\n'
          '• Notice board/official email/WhatsApp அறிவிப்புகளை தவறாமல் பார்க்க வேண்டும்\n'
          '• விசில் அடித்தல், சண்டை, Eve-teasing, Ragging — கண்டிப்பாக தடை\n\n'
          '**உடை விதி:**\n'
          '• எளிமையான, சுத்தமான, கல்வி சூழலுக்கு ஏற்ற உடை அணிய வேண்டும்\n\n'
          '**Cyber Security:**\n'
          '• வகுப்பு/லேபில் மொபைல் பயன்பாடு கட்டுப்படுத்தப்பட்டுள்ளது (ஆசிரியர் அனுமதியுடன் மட்டும்)\n'
          '• வகுப்பு/லேபில் புகைப்படம்/வீடியோ எடுக்க தடை\n'
          '• மற்ற மாணவர்களை அனுமதியின்றி புகைப்படம் எடுப்பது குற்றமாகும்\n'
          '• கல்லூரி தொடர்பான தகவல்களை Social media-வில் பதிவிட முதல்வர் அனுமதி தேவை\n\n'
          '**போதைப்பொருள் தடை:**\n'
          '• மது, சிகரெட், போதைப்பொருள் கல்லூரி வளாகத்தில் முற்றிலும் தடை — இது சட்டப்படி குற்றமாகும்\n\n'
          '**Ragging எதிர்ப்பு:**\n'
          '• UGC விதிகள் மற்றும் Tamil Nadu Prohibition of Ragging Act 1997-ஐ பின்பற்ற வேண்டும்\n'
          '• அனைத்து மாணவர்களும் UGC Anti-Ragging Portal-ல் Online Undertaking சமர்ப்பிக்க வேண்டும்\n\n'
          '**விதி மீறல் விளைவுகள்:**\n'
          'முதல்வருக்கு அபராதம் விதிக்கவும், தேர்வு தகுதி நீக்கவும், Suspend/Expel செய்யவும், சட்ட நடவடிக்கை எடுக்கவும் அதிகாரம் உண்டு.';
    }

    // ── Regulations ──
    if (_has(msg, ['ஒழுங்கு','பாடத்திட்டம்','r2021','r2017','regulation','syllabus','olungu'])) {
      return '📋 **கல்விமுறை விவரம்**\n\n'
          '**R2021 (2021 சேர்க்கை முதல்):**\n'
          '• CGPA அடிப்படையிலான மதிப்பீடு (10 புள்ளி அளவு)\n'
          '• ஒவ்வொரு பாடத்திலும் குறைந்தபட்சம் **50 மதிப்பெண்**\n'
          '• 8 பருவகால கட்டமைப்பு | Semester 5 முதல் Electives\n'
          '• 6 அல்லது 7-ஆம் பருவத்தில் கட்டாய Internship (4 வாரம்)\n'
          '• இறுதி பருவத்தில் Project + Viva\n\n'
          '**R2017 (2017–2020 சேர்க்கை):**\n'
          '• மதிப்பெண் அடிப்படை | 8-ஆம் பருவத்தில் Project\n\n'
          '**மதிப்பீட்டு அளவு (R2021):**\n'
          '• O (91–100) = 10 | A+ (81–90) = 9 | A (71–80) = 8\n'
          '• B+ (61–70) = 7 | B (56–60) = 6 | C (50–55) = 5\n\n'
          '📌 முழு விவரங்களுக்கு Student Portal அல்லது Academic Office.';
    }

    // ── Bonafide ──
    if (_has(msg, ['பொனாஃபைட்','சான்றிதழ்','bonafide','certificate','ponafide'])) {
      return '📄 **பொனாஃபைட் சான்றிதழ்**\n\n'
          '**எதற்கு தேவை:**\n'
          '• வங்கி கணக்கு திறக்க | பேருந்து சலுகை\n'
          '• Passport / Visa | உதவித்தொகை | Internship\n\n'
          '**படிகள்:**\n'
          '1️⃣ HOD அல்லது Academic Office-ஐ அணுகவும்\n'
          '2️⃣ கட்டண நிலுவை இல்லாமல் இருக்க வேண்டும்\n'
          '3️⃣ Student ID கட்டாயம் கொண்டு வரவும்\n'
          '4️⃣ விண்ணப்பப் படிவம் நிரப்பவும்\n'
          '✅ **3 வேலை நாட்களில்** சான்றிதழ் வழங்கப்படும்\n\n'
          '📍 Admin Block, Ground Floor | 9 AM–4 PM (திங்கள்–வெள்ளி)';
    }

    // ── Campus ──
    if (_has(msg, ['வளாகம்','கட்டிடம்','நூலகம்','உணவகம்','campus','block','library','canteen','hostel','enge','engu'])) {
      return '🗺️ **வளாக வழிகாட்டி**\n\n'
          '**கல்வி கட்டிடங்கள்:**\n'
          '• 🏛️ **A Block** — CSE & IT | முகப்பு வாயிலருகே\n'
          '• 🔬 **B Block** — ECE & EEE | மத்திய வளாகம்\n'
          '• ⚙️ **C Block** — Mech & Civil | B Block-க்கு பின்னால்\n'
          '• 🏢 **Admin Block** — அலுவலகங்கள் அனைத்தும்\n\n'
          '**வசதிகள்:**\n'
          '• 📚 நூலகம் — 8 AM–6 PM | 50,000+ புத்தகங்கள்\n'
          '• 🍽️ உணவகம் — 8 AM–5 PM\n'
          '• 🏠 ஆண் விடுதி — வடக்கு | Warden: Ext. 201\n'
          '• 🏠 பெண் விடுதி — தெற்கு | Warden: Ext. 202\n'
          '• 🏥 மருத்துவ அறை — முகப்பு வாயிலருகே | Ext. 115\n'
          '• 🎓 Seminar Hall — B Block, Ground Floor\n\n'
          '📍 முகப்பு வாயிலில் Campus Map Board பாருங்கள்.';
    }

    // ── Placements ──
    if (_has(msg, ['வேலை','பயிற்சி','placement','job','company','package','velai','payirchi'])) {
      return '💼 **வேலை வாய்ப்பு (2024)**\n\n'
          '• நிறுவனங்கள் வருகை: **85+**\n'
          '• வேலை பெற்றவர்கள்: **920 / 1,100** (83.6%)\n'
          '• அதிகபட்சம்: **₹18 LPA** (Zoho)\n'
          '• சராசரி: **₹5.2 LPA**\n\n'
          '**முக்கிய நிறுவனங்கள்:**\n'
          'TCS, Infosys, Wipro, Zoho, HCL, Cognizant, Hexaware\n\n'
          '**3-ஆம் ஆண்டு முதல் பயிற்சி:**\n'
          '• Aptitude & Reasoning\n'
          '• Technical Interview Prep\n'
          '• Communication & Mock Interviews\n\n'
          '📍 T&P Cell: Admin Block, 2-ஆம் நிலை | Ext. 105';
    }

    // ── Fees ──
    if (_has(msg, ['கட்டணம்','பணம்','fee','fees','kattanam','katnam','panam'])) {
      return '💰 **கட்டண விவரம் (2024–25)**\n\n'
          '• B.E / B.Tech: **₹65,000** / வருடம்\n'
          '• M.E / M.Tech: **₹55,000** / வருடம்\n'
          '• MBA: **₹80,000** / வருடம்\n'
          '• B.Sc: **₹28,000** / வருடம்\n'
          '• Hostel: **₹45,000** / வருடம்\n\n'
          '**செலுத்தும் முறைகள்:**\n'
          '• Online Portal | DD | UPI / Net Banking\n\n'
          '⚠️ நிலுவை இருந்தால் ₹100/நாள் அபராதம்.\n'
          '📍 Finance Office: Admin Block | 10 AM–3 PM';
    }

    // ── Scholarships ──
    if (_has(msg, ['உதவித்தொகை','scholarship','uthavithogai','concession'])) {
      return '🎓 **உதவித்தொகை விவரம்**\n\n'
          '• **SC/ST** — முழு கட்டண விலக்கு + ₹1,000/மாதம்\n'
          '• **BC/MBC** — 50–75% சலுகை\n'
          '• **சிறுபான்மை** — ₹30,000/வருடம்\n'
          '• **Merit** — 85%+ மதிப்பெண்: ₹15,000/வருடம்\n'
          '• **Sports Quota** — தேசிய வீரர்களுக்கு கட்டண விலக்கு\n'
          '• **AICTE Pragati** (பெண் மாணவர்கள்): ₹50,000/வருடம்\n\n'
          '**விண்ணப்பிக்க:**\n'
          '• Admin Office அல்லது NSP Portal\n'
          '• கடைசி நாள்: **செப்டம்பர் 30**';
    }

    // ── Thank you ──
    if (_has(msg, ['நன்றி','thanks','thank','nandri','nanri'])) {
      return '😊 மகிழ்ச்சி! வேறு ஏதாவது கேள்வி இருந்தால் கேளுங்கள். 🙏\n\n'
          '💡 வருகை கணக்கீடு வேண்டுமா? "32 out of 40" என்று சொல்லுங்கள்!';
    }

    // ── Default Tamil ──
    return '🤖 **"$original"** பற்றிய தகவல் என்னிடம் இல்லை.\n\n'
        'இந்த தலைப்புகளில் கேளுங்கள்:\n'
        '• 📋 கல்விமுறை, பாடத்திட்டம்\n'
        '• 📊 வருகை குறைவு\n'
        '• 🗺️ Campus, Block, Library\n'
        '• 💼 வேலை வாய்ப்பு\n'
        '• 🎓 கட்டணம், உதவித்தொகை\n'
        '• 📄 சான்றிதழ்கள்\n\n'
        '💡 நேரடியாக உங்கள் Department Office-ஐ தொடர்பு கொள்ளலாம்.';
  }

  // ── Helper ──────────────────────────────────────────────────
  static bool _has(String msg, List<String> keywords) {
    return keywords.any((k) => msg.contains(k));
  }
}