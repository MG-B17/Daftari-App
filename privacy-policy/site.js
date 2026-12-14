(function () {
  var STORAGE_KEY = 'daftari_lang';
  var SUPPORT_EMAIL = 'teamdaftari@gmail.com';

  var I18N = {
    en: {
      // Shared header & navigation
      'brand.subtitle': 'Policy v1.0 • App v1.0.0',
      'nav.policy': 'Privacy Policy',
      'nav.delete': 'Delete account',
      'footer.publisher': 'Daftari (دفتري) • Published by Team Daftari • Support:',

      // Privacy Policy page (/)
      'policy.meta.title': 'Daftari — Privacy Policy',
      'policy.meta.description':
        'Daftari (دفتري) Privacy Policy in Arabic and English: offline-first ledger, optional Supabase backup, Firebase Crashlytics, Shorebird updates, and data retention.',
      'policy.hero.title': 'Privacy Policy',
      'policy.hero.meta.versions': 'Policy v1.0 • Matched to App v1.0.0',
      'policy.hero.meta.updated': 'Last updated: December 14, 2026',
      'policy.hero.meta.publisher': 'Published by Team Daftari',
      'policy.hero.lead':
        'Daftari works completely offline as a guest without creating an account. This policy explains what information Daftari actually handles on your phone and through optional services.',

      'policy.offline.title': 'Offline-first commitment',
      'policy.offline.body':
        'You can use the local ledger on your phone without signing up or connecting to the internet. Cloud accounts, cloud backups, and external sharing only happen when you explicitly choose to use them.',

      'policy.local.title': 'Local ledger & contact data',
      'policy.local.bullet1':
        'Customer names, phone numbers, notes or addresses, credit and payment entries, and append-only edit/delete audit logs are stored locally on your device in an SQLite database.',
      'policy.local.bullet2':
        'Contact access is optional and triggered only when you tap Import from contacts. Daftari reads only the single contact you pick and never scans or uploads your address book.',
      'policy.local.bullet3':
        "Language, theme, and optional PIN/biometric lock settings stay on your device. PIN credentials are stored using Android secure storage, and biometric checks are handled by your device's operating system.",

      'policy.cloud.title': 'Optional Supabase account & cloud backups',
      'policy.cloud.bullet1':
        'You can use the local ledger as a guest without an account. Creating a cloud account and enabling cloud backup are optional; to create a cloud account, enter your email address, password, and shop name.',
      'policy.cloud.bullet2':
        'When signed in and linked, Daftari uploads your customers, transactions, audit history, and device-link metadata to Supabase to support backup, restore, and device transfer.',
      'policy.cloud.bullet3':
        'Cloud records are scoped to your authenticated account using Row Level Security.',

      'policy.sharing.title': 'Customer statement sharing',
      'policy.sharing.body':
        "Customer statements are generated locally on your device. Daftari shares a statement via WhatsApp or your device's share sheet only when you explicitly choose to share it. Once shared, Daftari cannot control or recall copies held by recipients or messaging apps.",

      'policy.crashlytics.title': 'Crash reporting (Firebase Crashlytics)',
      'policy.crashlytics.body':
        "Crash reporting is disabled by default and enabled only in release builds to improve stability. Firebase uses a Firebase installation ID and a separate Crashlytics installation identifier to support crash reporting; reports may include native crash stack traces and session, device, and app diagnostics. Daftari's own logger discards the originating error message and stack trace and does not attach customer names, phone numbers, or ledger amounts.",

      'policy.shorebird.title': 'App updates (Shorebird)',
      'policy.shorebird.body':
        'In versions with patch updates, Shorebird receives a random installation ID, app and release identifiers, platform and processor architecture, patch checks, installation results, and limited failure details. Its servers receive the connection IP, and Shorebird states it does not store that IP with patch events. These events contain no ledger records, are not linked to your Daftari account, and are not removed when you delete your Daftari account.',

      'policy.retention.title': 'Data retention',
      'policy.retention.bullet1.label': 'Local data:',
      'policy.retention.bullet1.text':
        'Ledger records (including soft-deleted records and append-only audit logs kept for balance integrity) remain on your device until you erase them, choose to erase them during account deletion, clear app data, or uninstall the app.',
      'policy.retention.bullet2.label': 'Cloud backups:',
      'policy.retention.bullet2.text':
        'Account and backup data in Supabase remain stored while your account is active. When in-app account deletion is confirmed, your Supabase account and cascaded cloud backup records are permanently deleted immediately.',
      'policy.retention.bullet3.label': 'Interrupted deletion recovery:',
      'policy.retention.bullet3.text':
        'A server-only confirmation receipt (random request UUID and SHA-256 token hash, storing no account ID or ledger data once completed) is written before deletion and marked completed afterward; after 24 hours it is treated as non-existent on every read and deleted automatically by a scheduled database job.',
      'policy.retention.bullet4.label': 'Crash diagnostics and email requests:',
      'policy.retention.bullet4.text':
        'Firebase Crashlytics diagnostics follow Firebase service retention policies, and email deletion requests are processed within 7 calendar days after verifying account ownership.',

      'policy.children.title': 'Intended audience',
      'policy.children.body':
        'Daftari is designed for merchants managing customer ledgers. It is not directed to children.',

      'policy.support.title': 'Questions, support & account deletion',
      'policy.support.body':
        'For privacy questions or support, email Team Daftari at:',
      'policy.support.emailLabel': 'Support email:',
      'policy.support.copyBtn': 'Copy email address',
      'policy.support.copied': 'Email address copied',
      'policy.support.mailtoBtn': 'Contact support by email',
      'policy.support.mailtoSubject': 'Daftari Support',
      'policy.support.deleteBtn': 'Delete your account',

      // Account Deletion page (/delete-account)
      'delete.meta.title': 'Delete your Daftari account and data',
      'delete.meta.description':
        'How to permanently delete your Daftari cloud account and data inside the app or by email without reinstalling.',
      'delete.hero.title': 'Delete your Daftari account and data',
      'delete.hero.meta': 'Daftari (دفتري) • Team Daftari',
      'delete.hero.meta.updated': 'Last updated: December 14, 2026',
      'delete.hero.lead':
        'You can permanently delete your Daftari cloud account and associated cloud backup data either inside the app or by emailing support—without reinstalling or opening the app.',

      'delete.inapp.title': '1. Delete your account inside the Daftari app',
      'delete.inapp.step1':
        'Open Daftari and go to Settings → Account → Delete account.',
      'delete.inapp.step2': 'Verify your account password inside the app.',
      'delete.inapp.step3':
        "If the phone holds your account's linked ledger, choose either Keep an offline copy on this phone or Erase the ledger from this phone.",
      'delete.inapp.step4':
        'Confirm deletion to permanently remove your cloud account and cloud backups immediately.',

      'delete.email.title': '2. Request deletion by email (without reinstalling the app)',
      'delete.email.step1':
        'From the email address registered to your Daftari account, send your deletion request to Daftari support at',
      'delete.email.step2':
        'Use the subject "Daftari Account Deletion Request" and include your registered email address (you may also include your registered shop name) so we can identify and verify your account.',
      'delete.email.step3.label': 'Ownership verification:',
      'delete.email.step3.text':
        'We verify account ownership through the email address registered to your account before executing any deletion request.',
      'delete.email.step4.label': 'Processing timeframe:',
      'delete.email.step4.text':
        'In-app deletion removes your cloud account and cloud backup records immediately upon confirmation. We complete email deletion requests within 7 calendar days after verifying ownership through the email address registered to the account, and we email you when the deletion is complete.',
      'delete.email.warning':
        'Security notice: Never send your password, app lock PIN, verification/OTP codes, or other sensitive credentials by email. Team Daftari will never ask for them.',
      'delete.email.boxLabel': 'Support email:',
      'delete.email.copyBtn': 'Copy email address',
      'delete.email.copied': 'Email address copied',
      'delete.email.mailtoBtn': 'Request account deletion by email',
      'delete.email.mailtoSubject': 'Daftari Account Deletion Request',

      'delete.data.title': '3. What data is deleted, retained, or stays on your device',
      'delete.data.deleted.label': 'Cloud data permanently deleted:',
      'delete.data.deleted.text':
        'Your Supabase authentication account (email address, login credentials, registered shop name metadata, and active sessions), cloud backup account/device-link credentials, backup batch metadata, device authority transfer records, and all cloud-backed ledger records (customer names, phone numbers, notes/addresses, credit and payment transactions, and transaction edit/delete audit logs).',
      'delete.data.retained.title': 'Data retained and retention periods:',
      'delete.data.retained.receipt.label': 'Interrupted in-app deletion recovery receipt (up to 24 hours):',
      'delete.data.retained.receipt.text':
        'A server-only confirmation receipt (random request UUID and SHA-256 token hash) is written before deletion and marked completed immediately after account removal (storing no account ID or ledger data once completed). After 24 hours, the receipt is treated as non-existent on every read and removed automatically by a scheduled database job.',
      'delete.data.retained.crashlytics.label': 'Crash reporting (Firebase Crashlytics):',
      'delete.data.retained.crashlytics.text':
        "Enabled only in release builds. Firebase uses a Firebase installation ID and a separate Crashlytics installation identifier to support crash reporting; reports may include native crash stack traces and session, device, and app diagnostics under Firebase's retention policies. Daftari's own logger strips the originating error message and stack trace and does not attach customer names, phone numbers, or ledger amounts.",
      'delete.data.retained.shorebird.label': 'App update telemetry (Shorebird):',
      'delete.data.retained.shorebird.text':
        'Install-level patch checks and results contain no ledger records and are not linked to your Daftari account, so deleting your account does not remove them.',
      'delete.data.retained.mail.label': 'Support email correspondence:',
      'delete.data.retained.mail.text':
        'Deletion emails sent to teamdaftari@gmail.com are used to verify ownership and process your request.',
      'delete.data.local.label': 'What stays on your device and previously shared statements:',
      'delete.data.local.text':
        "When deleting by email (or when choosing to keep an offline copy in-app), offline SQLite ledger copies remain on those devices until you erase them, clear app data, or uninstall Daftari. During in-app deletion, your local session, device backup credentials, and scheduled background backups are cleared, while optional app lock settings (PIN/biometric) and language/theme preferences remain on the phone. Customer statements previously shared via WhatsApp or your device's share sheet remain with recipients or messaging apps.",

      'delete.children.title': 'Intended audience',
      'delete.children.body':
        'Daftari is designed for merchants managing customer ledgers. It is not directed to children.',

      'delete.back.text': 'Looking for full details on how Daftari handles data?',
      'delete.back.btn': 'Read the Privacy Policy',
    },

    ar: {
      // Shared header & navigation
      'brand.subtitle': 'إصدار السياسة 1.0 • إصدار التطبيق 1.0.0',
      'nav.policy': 'سياسة الخصوصية',
      'nav.delete': 'حذف الحساب',
      'footer.publisher': 'دفتري (Daftari) • ينشره فريق دفتري • الدعم:',

      // Privacy Policy page (/)
      'policy.meta.title': 'دفتري — سياسة الخصوصية',
      'policy.meta.description':
        'سياسة الخصوصية لتطبيق دفتري (Daftari) بالعربية والإنجليزية: الدفتر المحلي بدون إنترنت، النسخ الاحتياطي الاختياري عبر Supabase، تقارير الأعطال وتحديثات التطبيق.',
      'policy.hero.title': 'سياسة الخصوصية',
      'policy.hero.meta.versions': 'إصدار السياسة 1.0 • متوافقة مع إصدار التطبيق 1.0.0',
      'policy.hero.meta.updated': 'آخر تحديث: 14 ديسمبر 2026',
      'policy.hero.meta.publisher': 'ينشره فريق دفتري',
      'policy.hero.lead':
        'يعمل دفتري بالكامل بدون إنترنت كضيف دون الحاجة إلى إنشاء حساب. توضح هذه السياسة البيانات التي يتعامل معها التطبيق فعليًا على هاتفك ومن خلال الخدمات الاختيارية.',

      'policy.offline.title': 'التزام بالعمل بدون إنترنت',
      'policy.offline.body':
        'يمكنك استخدام الدفتر المحلي على هاتفك دون إنشاء حساب أو الاتصال بالإنترنت. لا يُنشأ الحساب السحابي ولا يُفعَّل النسخ الاحتياطي ولا تُشارك كشوف الحساب إلا عندما تختار ذلك صراحةً.',

      'policy.local.title': 'بيانات الدفتر المحلي وجهات الاتصال',
      'policy.local.bullet1':
        'تُحفظ أسماء العملاء وأرقام هواتفهم والملاحظات أو العناوين وحركات الآجل والمدفوعات وسجل تدقيق التعديلات والحذف محليًا على جهازك في قاعدة بيانات SQLite.',
      'policy.local.bullet2':
        'الوصول إلى جهات الاتصال اختياري ويحدث فقط عند الضغط على سحب من جهات الاتصال. يقرأ دفتري جهة الاتصال الواحدة التي تختارها فقط ولا يمسح أو يرفع سجل هاتفك.',
      'policy.local.bullet3':
        'تبقى إعدادات اللغة والمظهر وقفل التطبيق الاختياري بالرمز أو البصمة على جهازك. تُحفظ بيانات رمز القفل في التخزين الآمن لنظام أندرويد، وتتم مصادقة البصمة عبر نظام التشغيل.',

      'policy.cloud.title': 'حساب Supabase الاختياري والنسخ الاحتياطي السحابي',
      'policy.cloud.bullet1':
        'يمكنك استخدام الدفتر المحلي كضيف دون إنشاء حساب. إنشاء حساب سحابي وتفعيل النسخ الاحتياطي أمر اختياري، لكن عند إنشاء حساب سحابي يتطلب التسجيل إدخال بريدك الإلكتروني وكلمة المرور واسم المحل.',
      'policy.cloud.bullet2':
        'عند تسجيل الدخول وربط الدفتر، يرفع دفتري بيانات العملاء والحركات وسجل التدقيق وبيانات ربط الجهاز إلى Supabase لدعم النسخ الاحتياطي والاستعادة ونقل الدفتر لهاتف آخر.',
      'policy.cloud.bullet3':
        'تُقيَّد السجلات السحابية بحسابك الموثّق فقط باستخدام سياسات Row Level Security.',

      'policy.sharing.title': 'مشاركة كشوف حساب العملاء',
      'policy.sharing.body':
        'تُنشأ كشوف حساب العملاء محليًا على جهازك. يشارك دفتري كشف الحساب عبر واتساب أو قائمة المشاركة في جهازك فقط عندما تختار المشاركة صراحةً. وبعد المشاركة، لا يمكن لدفتري التحكم في النسخ التي وصلت إلى المستلمين أو تطبيقات المراسلة أو استرجاعها.',

      'policy.crashlytics.title': 'تقارير الأعطال (Firebase Crashlytics)',
      'policy.crashlytics.body':
        'تُعطَّل تقارير الأعطال افتراضيًا وتُفعَّل فقط في إصدارات النشر لتحسين الاستقرار. تستخدم Firebase معرّف تثبيت Firebase ومعرّفًا منفصلًا لتثبيت Crashlytics لدعم تقارير الأعطال، وقد تشمل التقارير تتبّع الاستدعاءات الأصلية للأعطال وبيانات تشخيص الجلسة والجهاز والتطبيق. يستبعد مسجّل دفتري رسالة الخطأ الأصلية وتتبّعها ولا يرفق أسماء العملاء أو أرقام هواتفهم أو مبالغ الدفتر.',

      'policy.shorebird.title': 'تحديثات التطبيق (Shorebird)',
      'policy.shorebird.body':
        'في الإصدارات التي تدعم التصحيحات، تتلقّى Shorebird معرّف تثبيت عشوائيًا ومعرّفات التطبيق والإصدار والمنصّة ومعمارية المعالج وعمليات التحقّق من التصحيحات ونتائج تثبيتها وتفاصيل محدودة عن الإخفاقات. يصل عنوان IP إلى الخوادم عند الاتصال، وتذكر Shorebird أنها لا تحتفظ به مع أحداث التصحيح. لا تتضمّن هذه الأحداث سجلات الدفتر ولا ترتبط بحسابك في دفتري، ولا تُحذف عند حذف حساب دفتري.',

      'policy.retention.title': 'الاحتفاظ بالبيانات',
      'policy.retention.bullet1.label': 'البيانات المحلية:',
      'policy.retention.bullet1.text':
        'تبقى سجلات الدفتر (بما في ذلك السجلات المحذوفة مبدئيًا وسجل التدقيق المحفوظ لضمان دقة الأرصدة) على جهازك حتى تقوم بمسحها أو اختيار مسحها أثناء حذف الحساب أو مسح بيانات التطبيق أو إلغاء تثبيته.',
      'policy.retention.bullet2.label': 'النسخ السحابية:',
      'policy.retention.bullet2.text':
        'تبقى بيانات الحساب والنسخ الاحتياطية في Supabase ما دام حسابك نشطًا. وعند تأكيد حذف الحساب من داخل التطبيق، يُحذف حسابك في Supabase وجميع سجلات النسخ السحابي المرتبطة به نهائيًا وفورًا.',
      'policy.retention.bullet3.label': 'استرداد الحذف المتوقف:',
      'policy.retention.bullet3.text':
        'يُكتب سجل تأكيد خادمي مؤقت (معرّف طلب عشوائي وتجزئة SHA-256، دون معرّف حساب أو بيانات دفتر بعد الاكتمال) قبل الحذف ويُعلَّم كمكتمل بعده؛ ويُعامل كغير موجود عند كل قراءة بعد 24 ساعة ثم يُحذف تلقائيًا عبر مهمة مجدولة في قاعدة البيانات.',
      'policy.retention.bullet4.label': 'تقارير الأعطال وطلبات البريد:',
      'policy.retention.bullet4.text':
        'تخضع بيانات تشخيص Firebase Crashlytics لسياسات احتفاظ Firebase، وتُكمل طلبات الحذف المرسلة بالبريد الإلكتروني خلال 7 أيام تقويمية من التحقق من ملكية الحساب.',

      'policy.children.title': 'الفئة المستهدفة',
      'policy.children.body':
        'صُمّم دفتري للتجّار لإدارة حسابات عملائهم، وهو غير موجّه إلى الأطفال.',

      'policy.support.title': 'الأسئلة والدعم وحذف الحساب',
      'policy.support.body':
        'للاستفسارات المتعلقة بالخصوصية أو الدعم، تواصل مع فريق دفتري عبر البريد الإلكتروني:',
      'policy.support.emailLabel': 'البريد الإلكتروني للدعم:',
      'policy.support.copyBtn': 'نسخ البريد الإلكتروني',
      'policy.support.copied': 'تم نسخ البريد الإلكتروني',
      'policy.support.mailtoBtn': 'التواصل عبر البريد الإلكتروني',
      'policy.support.mailtoSubject': 'دعم تطبيق دفتري',
      'policy.support.deleteBtn': 'حذف حسابك',

      // Account Deletion page (/delete-account)
      'delete.meta.title': 'حذف حساب دفتري والبيانات',
      'delete.meta.description':
        'كيفية حذف حسابك السحابي وبياناتك في تطبيق دفتري (Daftari) نهائيًا من داخل التطبيق أو عبر البريد الإلكتروني دون إعادة تثبيت التطبيق.',
      'delete.hero.title': 'حذف حساب دفتري والبيانات',
      'delete.hero.meta': 'دفتري (Daftari) • فريق دفتري',
      'delete.hero.meta.updated': 'آخر تحديث: 14 ديسمبر 2026',
      'delete.hero.lead':
        'يمكنك حذف حسابك السحابي في تطبيق دفتري (Daftari) والبيانات المرتبطة به إما من داخل التطبيق مباشرةً، أو عبر البريد الإلكتروني للدعم دون الحاجة إلى إعادة تثبيت التطبيق أو فتحه.',

      'delete.inapp.title': '1. حذف الحساب من داخل تطبيق دفتري',
      'delete.inapp.step1':
        'افتح تطبيق دفتري (Daftari) وانتقل إلى الإعدادات ← الحساب ← حذف الحساب.',
      'delete.inapp.step2': 'أكّد كلمة مرور حسابك داخل التطبيق.',
      'delete.inapp.step3':
        'إذا كان الدفتر المحلي مرتبطًا بحسابك، اختر إما الاحتفاظ بنسخة محلية على هذا الهاتف أو مسح الدفتر من هذا الهاتف.',
      'delete.inapp.step4':
        'اضغط تأكيد الحذف لإزالة حسابك السحابي ونسخك السحابية نهائيًا وفورًا.',

      'delete.email.title': '2. طلب حذف الحساب عبر البريد الإلكتروني (دون إعادة تثبيت التطبيق)',
      'delete.email.step1':
        'من نفس البريد الإلكتروني المسجّل في حسابك في دفتري، أرسل طلب الحذف إلى دعم دفتري على العنوان:',
      'delete.email.step2':
        'استخدم العنوان «طلب حذف حساب دفتري» واذكر بريدك الإلكتروني المسجل (ويمكنك أيضًا ذكر اسم المحل المسجل في الحساب) للمساعدة في التحقق من ملكية الحساب.',
      'delete.email.step3.label': 'التحقق من ملكية الحساب:',
      'delete.email.step3.text':
        'نتحقق من ملكية الحساب عبر البريد الإلكتروني المسجل قبل تنفيذ أي طلب حذف.',
      'delete.email.step4.label': 'مدة المعالجة:',
      'delete.email.step4.text':
        'يُحذف الحساب السحابي وبيانات النسخ الاحتياطي فورًا عند الحذف من داخل التطبيق. ونُكمل طلبات الحذف المرسلة بالبريد الإلكتروني خلال 7 أيام تقويمية من التحقق من ملكية الحساب عبر بريده المسجّل، ونرسل إليك رسالة عند اكتمال الحذف.',
      'delete.email.warning':
        'تنبيه أمني: لا تُرسل أبدًا كلمة المرور أو رمز قفل التطبيق (PIN) أو رموز التحقق (OTP) أو أي بيانات اعتماد حساسة عبر البريد الإلكتروني. لن يطلب فريق دفتري منك هذه البيانات أبدًا.',
      'delete.email.boxLabel': 'البريد الإلكتروني للدعم:',
      'delete.email.copyBtn': 'نسخ البريد الإلكتروني',
      'delete.email.copied': 'تم نسخ البريد الإلكتروني',
      'delete.email.mailtoBtn': 'إرسال طلب حذف الحساب عبر البريد الإلكتروني',
      'delete.email.mailtoSubject': 'طلب حذف حساب دفتري',

      'delete.data.title': '3. البيانات التي تُحذف، والبيانات المحتفظ بها، وما يبقى على جهازك',
      'delete.data.deleted.label': 'البيانات السحابية التي تُحذف نهائيًا:',
      'delete.data.deleted.text':
        'حساب المصادقة في Supabase (البريد الإلكتروني، بيانات تسجيل الدخول، اسم المحل المسجل، وإلغاء الجلسات النشطة)، وبيانات ربط الأجهزة والنسخ الاحتياطي ونقل الصلاحية السحابية، وجميع سجلات الدفتر المرفوعة في النسخ الاحتياطي السحابي (أسماء العملاء، أرقام الهواتف، الملاحظات والعناوين، حركات الآجل والمدفوعات، وسجل تدقيق التعديلات والحذف).',
      'delete.data.retained.title': 'البيانات المحتفظ بها وفترات الاحتفاظ:',
      'delete.data.retained.receipt.label': 'سجل استرداد الحذف المنقطع من داخل التطبيق (حتى 24 ساعة):',
      'delete.data.retained.receipt.text':
        'يُكتب سجل تأكيد خادمي مؤقت (معرّف طلب عشوائي وتجزئة SHA-256) قبل تنفيذ الحذف ثم يُعلَّم كمكتمل فور إزالة الحساب (دون أي معرّف حساب أو بيانات دفتر بعد الاكتمال). يُعامل هذا السجل كغير موجود عند كل قراءة بعد مرور 24 ساعة وتُزيله مهمة مجدولة في قاعدة البيانات تلقائيًا.',
      'delete.data.retained.crashlytics.label': 'تقارير الأعطال (Firebase Crashlytics):',
      'delete.data.retained.crashlytics.text':
        'تُفعَّل فقط في إصدارات النشر. تستخدم Firebase معرّف تثبيت Firebase ومعرّفًا منفصلًا لتثبيت Crashlytics لدعم تقارير الأعطال، وقد تشمل التقارير تتبّع الاستدعاءات الأصلية للأعطال وبيانات تشخيص الجلسة والجهاز والتطبيق وفق سياسات احتفاظ Firebase. يستبعد مسجّل دفتري رسالة الخطأ الأصلية وتتبّعها ولا يرفق أسماء العملاء أو أرقام هواتفهم أو مبالغ الدفتر.',
      'delete.data.retained.shorebird.label': 'بيانات تحديثات التطبيق (Shorebird):',
      'delete.data.retained.shorebird.text':
        'لا تتضمّن عمليات التحقق من التصحيحات ونتائجها على مستوى التثبيت أي سجلات دفتر ولا ترتبط بحسابك في دفتري، ولا تُحذف عند حذف الحساب.',
      'delete.data.retained.mail.label': 'رسائل الدعم عبر البريد الإلكتروني:',
      'delete.data.retained.mail.text':
        'تُستخدم رسائل طلب الحذف المرسلة إلى teamdaftari@gmail.com للتحقق من ملكية الحساب ومعالجة الطلب.',
      'delete.data.local.label': 'البيانات التي تبقى على جهازك وكشوف الحساب المشتركة سابقًا:',
      'delete.data.local.text':
        'عند الحذف عبر البريد الإلكتروني (أو عند اختيار الاحتفاظ بنسخة محلية داخل التطبيق)، تبقى النسخ المحلية في قاعدة بيانات SQLite على الهواتف التي حُفظت عليها حتى تقوم بمسحها أو مسح بيانات التطبيق أو إلغاء تثبيته. عند الحذف من داخل التطبيق، يُزال تسجيل الدخول المحلي وارتباط الجهاز والنسخ المجدول، بينما يبقى قفل التطبيق (الرمز أو البصمة) وتفضيلات اللغة والمظهر على جهازك. كما تبقى كشوف الحساب التي شاركتها سابقًا عبر واتساب أو تطبيقات المشاركة لدى المستلمين.',

      'delete.children.title': 'الفئة المستهدفة',
      'delete.children.body':
        'صُمّم دفتري للتجّار لإدارة حسابات عملائهم، وهو غير موجّه إلى الأطفال.',

      'delete.back.text': 'هل تبحث عن التفاصيل الكاملة لكيفية تعامل دفتري مع البيانات؟',
      'delete.back.btn': 'اقرأ سياسة الخصوصية',
    },
  };

  function normalizeLang(raw) {
    if (!raw || typeof raw !== 'string') return null;
    var lower = raw.trim().toLowerCase();
    if (lower === 'ar' || lower.indexOf('ar-') === 0) return 'ar';
    if (lower === 'en' || lower.indexOf('en-') === 0) return 'en';
    return null;
  }

  function readStoredLang() {
    try {
      return normalizeLang(window.localStorage.getItem(STORAGE_KEY));
    } catch (_) {
      return null;
    }
  }

  function writeStoredLang(lang) {
    try {
      window.localStorage.setItem(STORAGE_KEY, lang);
    } catch (_) {}
  }

  function detectInitialLang() {
    var params = new URLSearchParams(window.location.search);
    var fromQuery = normalizeLang(params.get('lang'));
    if (fromQuery) return fromQuery;

    var fromStorage = readStoredLang();
    if (fromStorage) return fromStorage;

    var browserLang =
      (navigator.languages && navigator.languages[0]) || navigator.language || '';
    return normalizeLang(browserLang) === 'ar' ? 'ar' : 'en';
  }

  function buildPageHref(basePath, lang) {
    return basePath + '?lang=' + encodeURIComponent(lang);
  }

  function applyLanguage(lang, updateUrl) {
    var resolved = lang === 'ar' ? 'ar' : 'en';
    var dict = I18N[resolved];
    var page = document.body.getAttribute('data-page') || 'policy';

    document.documentElement.lang = resolved;
    document.documentElement.dir = resolved === 'ar' ? 'rtl' : 'ltr';

    var titleKey = page + '.meta.title';
    var descKey = page + '.meta.description';
    if (dict[titleKey]) {
      document.title = dict[titleKey];
    }
    var metaDesc = document.querySelector('meta[name="description"]');
    if (metaDesc && dict[descKey]) {
      metaDesc.setAttribute('content', dict[descKey]);
    }

    document.querySelectorAll('[data-i18n]').forEach(function (el) {
      var key = el.getAttribute('data-i18n');
      if (key && Object.prototype.hasOwnProperty.call(dict, key)) {
        el.textContent = dict[key];
      }
    });

    document.querySelectorAll('[data-mailto-subject-key]').forEach(function (link) {
      var subjectKey = link.getAttribute('data-mailto-subject-key');
      var subject = (subjectKey && dict[subjectKey]) || '';
      link.setAttribute(
        'href',
        'mailto:' + SUPPORT_EMAIL + '?subject=' + encodeURIComponent(subject),
      );
    });

    document.querySelectorAll('[data-copied-key]').forEach(function (btn) {
      var copiedKey = btn.getAttribute('data-copied-key');
      if (copiedKey && dict[copiedKey]) {
        btn.setAttribute('data-copied-label', dict[copiedKey]);
      }
    });

    document.querySelectorAll('[data-page-link]').forEach(function (link) {
      var basePath = link.getAttribute('data-page-link');
      if (basePath) {
        link.setAttribute('href', buildPageHref(basePath, resolved));
      }
    });

    var btnAr = document.getElementById('btn-ar');
    var btnEn = document.getElementById('btn-en');
    if (btnAr) btnAr.setAttribute('aria-pressed', String(resolved === 'ar'));
    if (btnEn) btnEn.setAttribute('aria-pressed', String(resolved === 'en'));

    writeStoredLang(resolved);

    if (updateUrl && window.history && window.history.replaceState) {
      var url = new URL(window.location.href);
      url.searchParams.set('lang', resolved);
      window.history.replaceState(null, '', url.pathname + url.search);
    }
  }

  function fallbackCopy(text, onSuccess) {
    var area = document.createElement('textarea');
    area.value = text;
    area.setAttribute('readonly', '');
    area.style.position = 'fixed';
    area.style.opacity = '0';
    document.body.appendChild(area);
    area.select();
    try {
      if (document.execCommand('copy')) {
        onSuccess();
      }
    } catch (_) {}
    document.body.removeChild(area);
  }

  function wireCopyButtons() {
    document.querySelectorAll('[data-copy-email]').forEach(function (button) {
      button.addEventListener('click', function () {
        var email = button.getAttribute('data-copy-email') || SUPPORT_EMAIL;
        var copiedLabel = button.getAttribute('data-copied-label') || 'Copied';
        var section = button.closest('section');
        var statusEl = section ? section.querySelector('[data-copy-status]') : null;

        function showStatus() {
          if (statusEl) {
            statusEl.textContent = copiedLabel;
          }
        }

        if (navigator.clipboard && navigator.clipboard.writeText) {
          navigator.clipboard
            .writeText(email)
            .then(showStatus)
            .catch(function () {
              fallbackCopy(email, showStatus);
            });
        } else {
          fallbackCopy(email, showStatus);
        }
      });
    });
  }

  function init() {
    var initialLang = detectInitialLang();
    var page = document.body.getAttribute('data-page') || 'policy';

    // Backward compatibility: forward legacy /#delete-account links to /delete-account.
    if (page === 'policy') {
      var hash = (window.location.hash || '').toLowerCase();
      if (
        hash === '#delete-account' ||
        hash === '#account-deletion' ||
        hash === '#account-deletion-ar'
      ) {
        var forwardLang =
          hash === '#account-deletion'
            ? 'en'
            : hash === '#account-deletion-ar'
              ? 'ar'
              : initialLang;
        window.location.replace(buildPageHref('/delete-account', forwardLang));
        return;
      }
    }

    applyLanguage(initialLang, true);

    var btnAr = document.getElementById('btn-ar');
    var btnEn = document.getElementById('btn-en');
    if (btnAr) {
      btnAr.addEventListener('click', function () {
        applyLanguage('ar', true);
      });
    }
    if (btnEn) {
      btnEn.addEventListener('click', function () {
        applyLanguage('en', true);
      });
    }

    wireCopyButtons();
  }

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = { I18N: I18N, normalizeLang: normalizeLang };
  } else if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
