import '../models/medicine.dart';

/// Static, offline-first medicine database.
///
/// EDUCATIONAL CONTENT ONLY. Every entry here must be reviewed and signed
/// off by licensed medical/pharmacy professionals before this app is used
/// by real patients. Dosages shown are typical adult ranges only.
final List<Medicine> medicineDatabase = [
  // ---------------------------------------------------------------------
  // Pain Relievers
  // ---------------------------------------------------------------------
  Medicine(
    id: 'paracetamol',
    names: {'en': 'Paracetamol'},
    descriptions: {
      'en': 'A common analgesic and antipyretic used to relieve mild-to-moderate pain and reduce fever.',
    },
    genericName: 'Acetaminophen',
    category: 'Pain Reliever',
    uses: const ['Fever', 'Headache', 'Body ache', 'Toothache', 'Cold & flu symptoms'],
    dosageInfo: const DosageInfo(
      typicalDose: '500-1000 mg every 4-6 hours',
      maxDailyDose: '3000-4000 mg (do not exceed)',
      form: 'Tablet / Syrup / Suppository',
      frequency: 'Every 4-6 hours as needed',
      specialInstructions: 'Can be taken with or without food. Avoid alcohol.',
    ),
    sideEffects: const ['Nausea (rare)', 'Rash (rare)', 'Liver damage in overdose'],
    warnings: const [
      'Do not exceed the maximum daily dose.',
      'Check other medicines for hidden paracetamol content to avoid double-dosing.',
    ],
    contraindications: const ['Severe liver disease', 'Known allergy to paracetamol'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Warfarin',
        severity: InteractionSeverity.moderate,
        description: 'Prolonged regular use may enhance the blood-thinning effect.',
      ),
      MedicineInteraction(
        interactingDrug: 'Alcohol',
        severity: InteractionSeverity.major,
        description: 'Increases risk of liver toxicity.',
      ),
    ],
    pregnancySafety: PregnancySafety.b,
    animationAsset: 'assets/animations/medicines/paracetamol.json',
    tip: 'The safest first choice for fever and mild pain when taken at the correct dose.',
    expiryWarning: 'Do not use beyond the printed expiry date; discard discolored tablets.',
  ),

  Medicine(
    id: 'ibuprofen',
    names: {'en': 'Ibuprofen'},
    descriptions: {
      'en': 'A nonsteroidal anti-inflammatory drug (NSAID) used for pain, inflammation, and fever.',
    },
    genericName: 'Ibuprofen',
    category: 'Pain Reliever',
    uses: const ['Pain', 'Inflammation', 'Fever', 'Menstrual cramps', 'Arthritis pain'],
    dosageInfo: const DosageInfo(
      typicalDose: '200-400 mg every 6-8 hours',
      maxDailyDose: '1200 mg (OTC) / 3200 mg (prescription, supervised)',
      form: 'Tablet / Syrup / Gel',
      frequency: 'Every 6-8 hours with food',
      specialInstructions: 'Take with food or milk to reduce stomach irritation.',
    ),
    sideEffects: const ['Stomach upset', 'Heartburn', 'Dizziness', 'Fluid retention'],
    warnings: const [
      'Avoid on an empty stomach.',
      'Not recommended for long-term use without medical supervision.',
    ],
    contraindications: const [
      'Active peptic ulcer',
      'Severe kidney disease',
      'Third trimester of pregnancy',
    ],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Aspirin',
        severity: InteractionSeverity.moderate,
        description: 'May reduce the cardioprotective effect of low-dose aspirin.',
      ),
      MedicineInteraction(
        interactingDrug: 'Blood pressure medicines',
        severity: InteractionSeverity.moderate,
        description: 'Can reduce effectiveness and raise blood pressure.',
      ),
    ],
    pregnancySafety: PregnancySafety.c,
    animationAsset: 'assets/animations/medicines/ibuprofen.json',
    tip: 'Better than paracetamol for pain with visible swelling or inflammation.',
    expiryWarning: 'Discard if syrup smells vinegary or tablets are crumbling.',
  ),

  // ---------------------------------------------------------------------
  // Female‑specific: Folic Acid
  // ---------------------------------------------------------------------
  Medicine(
    id: 'folic_acid',
    names: {'en': 'Folic Acid'},
    descriptions: {
      'en': 'Essential B vitamin, especially important during pregnancy for fetal neural tube development.',
    },
    genericName: 'Folate',
    category: 'Vitamin / Supplement',
    uses: const ['Pregnancy support', 'Folate deficiency', 'Anaemia prevention'],
    dosageInfo: const DosageInfo(
      typicalDose: '400‑800 mcg daily',
      maxDailyDose: '1000 mcg (unless prescribed higher)',
      form: 'Tablet',
      frequency: 'Once daily',
      specialInstructions: 'Take at the same time each day; can be taken with or without food.',
    ),
    sideEffects: const ['Uncommon; may cause nausea or bloating'],
    warnings: const ['Do not exceed recommended dose without medical advice.'],
    contraindications: const ['Known allergy to folic acid'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Methotrexate',
        severity: InteractionSeverity.moderate,
        description: 'May reduce effectiveness of methotrexate; consult doctor.',
      ),
    ],
    pregnancySafety: PregnancySafety.a,
    animationAsset: 'assets/animations/medicines/folic_acid.json',
    tip: 'Essential before and during early pregnancy – start at least one month before conception.',
    expiryWarning: 'Store in a cool, dry place away from light.',
    genderTag: 'female', // recommended for women
  ),

  // ---------------------------------------------------------------------
  // Male‑specific: Finasteride
  // ---------------------------------------------------------------------
  Medicine(
    id: 'finasteride',
    names: {'en': 'Finasteride'},
    descriptions: {
      'en': 'Used to treat benign prostatic hyperplasia (BPH) and male pattern baldness.',
    },
    genericName: 'Finasteride',
    category: 'Prostate / Hair Loss',
    uses: const ['Benign prostatic hyperplasia', 'Male pattern hair loss (androgenetic alopecia)'],
    dosageInfo: const DosageInfo(
      typicalDose: '1 mg (hair loss) or 5 mg (BPH) once daily',
      maxDailyDose: '5 mg',
      form: 'Tablet',
      frequency: 'Once daily',
      specialInstructions: 'May be taken with or without food; consistent timing helps.',
    ),
    sideEffects: const ['Decreased libido', 'Erectile dysfunction', 'Breast tenderness (rare)'],
    warnings: const [
      'Women who are or may become pregnant must not handle crushed tablets.',
      'May affect PSA test results for prostate cancer screening.',
    ],
    contraindications: const [
      'Pregnancy (contraindicated in women)',
      'Known hypersensitivity to finasteride',
    ],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Other 5‑alpha‑reductase inhibitors',
        severity: InteractionSeverity.moderate,
        description: 'Concurrent use may increase side effects without added benefit.',
      ),
    ],
    pregnancySafety: PregnancySafety.x,
    animationAsset: 'assets/animations/medicines/finasteride.json',
    tip: 'Effects on hair growth may take 3–6 months; continue for sustained benefit.',
    expiryWarning: 'Keep tablets in original container, away from moisture.',
    genderTag: 'male', // recommended for men
  ),

  Medicine(
    id: 'aspirin',
    names: {'en': 'Aspirin'},
    descriptions: {
      'en': 'An NSAID also used at low doses for heart attack and stroke prevention due to its blood-thinning effect.',
    },
    genericName: 'Acetylsalicylic acid',
    category: 'Pain Reliever',
    uses: const ['Pain relief', 'Fever', 'Low-dose heart attack prevention'],
    dosageInfo: const DosageInfo(
      typicalDose: '325-650 mg every 4 hours (pain) or 75-150 mg daily (cardio-protective)',
      maxDailyDose: '4000 mg (pain use)',
      form: 'Tablet / Chewable tablet',
      frequency: 'As directed by use case',
      specialInstructions: 'Chew immediately if used during a suspected heart attack, per emergency guidance.',
    ),
    sideEffects: const ['Stomach irritation', 'Bleeding risk', 'Tinnitus (high doses)'],
    warnings: const [
      'Never give to children or teenagers with viral illness (risk of Reye syndrome).',
      'Increases bleeding risk before surgery.',
    ],
    contraindications: const ['Bleeding disorders', 'Active ulcer', 'Children under 16 with viral infection'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Warfarin',
        severity: InteractionSeverity.major,
        description: 'Significantly increases bleeding risk.',
      ),
      MedicineInteraction(
        interactingDrug: 'Ibuprofen',
        severity: InteractionSeverity.moderate,
        description: 'Can blunt the antiplatelet effect if taken too close together.',
      ),
    ],
    pregnancySafety: PregnancySafety.d,
    animationAsset: 'assets/animations/medicines/aspirin.json',
    tip: 'In a suspected heart attack, chewing an aspirin can help — but call emergency services first.',
    expiryWarning: 'Discard tablets that smell like vinegar; this indicates breakdown.',
    // genderTag omitted = recommended for all
  ),

  // ---------------------------------------------------------------------
  // Antibiotics
  // ---------------------------------------------------------------------
  Medicine(
    id: 'amoxicillin',
    names: {'en': 'Amoxicillin'},
    descriptions: {
      'en': 'A penicillin-type antibiotic used to treat a wide range of bacterial infections.',
    },
    genericName: 'Amoxicillin',
    category: 'Antibiotic',
    uses: const ['Respiratory tract infections', 'Ear infections', 'Urinary tract infections', 'Dental infections'],
    dosageInfo: const DosageInfo(
      typicalDose: '250-500 mg every 8 hours',
      maxDailyDose: 'As prescribed by physician (typically up to 1500-3000 mg/day)',
      form: 'Capsule / Syrup',
      frequency: 'Every 8 hours, complete the full course',
      specialInstructions: 'Complete the full prescribed course even if symptoms improve early.',
    ),
    sideEffects: const ['Diarrhea', 'Nausea', 'Rash', 'Yeast infection'],
    warnings: const [
      'Stopping early can contribute to antibiotic resistance.',
      'Seek care immediately for signs of severe allergic reaction (swelling, difficulty breathing).',
    ],
    contraindications: const ['Known penicillin allergy'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Oral contraceptives',
        severity: InteractionSeverity.minor,
        description: 'May slightly reduce effectiveness; use backup contraception during the course.',
      ),
    ],
    pregnancySafety: PregnancySafety.b,
    animationAsset: 'assets/animations/medicines/amoxicillin.json',
    tip: 'Always finish the full antibiotic course, even after you feel better.',
    expiryWarning: 'Reconstituted syrup typically expires within 7-14 days even if refrigerated.',
  ),

  Medicine(
    id: 'azithromycin',
    names: {'en': 'Azithromycin'},
    descriptions: {
      'en': 'A macrolide antibiotic often prescribed as a short 3-5 day course for various infections.',
    },
    genericName: 'Azithromycin',
    category: 'Antibiotic',
    uses: const ['Respiratory infections', 'Skin infections', 'Some sexually transmitted infections'],
    dosageInfo: const DosageInfo(
      typicalDose: '500 mg on day 1, then 250 mg daily for 4 days',
      maxDailyDose: 'As prescribed by physician',
      form: 'Tablet / Syrup',
      frequency: 'Once daily',
      specialInstructions: 'Take on an empty stomach for better absorption unless advised otherwise.',
    ),
    sideEffects: const ['Stomach upset', 'Diarrhea', 'Heart rhythm changes (rare)'],
    warnings: const ['Caution in patients with existing heart rhythm problems.'],
    contraindications: const ['Known macrolide allergy', 'Severe liver disease'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Antacids',
        severity: InteractionSeverity.minor,
        description: 'Can reduce absorption if taken at the same time; space doses apart.',
      ),
    ],
    pregnancySafety: PregnancySafety.b,
    animationAsset: 'assets/animations/medicines/azithromycin.json',
    tip: 'Its short course makes it easier to complete fully compared to longer antibiotics.',
    expiryWarning: 'Discard unused reconstituted suspension after 10 days.',
  ),

  // ---------------------------------------------------------------------
  // Cardiovascular
  // ---------------------------------------------------------------------
  Medicine(
    id: 'losartan',
    names: {'en': 'Losartan'},
    descriptions: {
      'en': 'An angiotensin receptor blocker (ARB) used to treat high blood pressure.',
    },
    genericName: 'Losartan potassium',
    category: 'Cardiovascular',
    uses: const ['High blood pressure', 'Kidney protection in diabetes'],
    dosageInfo: const DosageInfo(
      typicalDose: '50 mg once daily',
      maxDailyDose: '100 mg',
      form: 'Tablet',
      frequency: 'Once daily, same time each day',
      specialInstructions: 'Can be taken with or without food.',
    ),
    sideEffects: const ['Dizziness', 'Fatigue', 'High potassium levels'],
    warnings: const ['Monitor blood pressure regularly.', 'Avoid abrupt discontinuation without medical advice.'],
    contraindications: const ['Pregnancy', 'Severe kidney impairment (without supervision)'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Potassium supplements',
        severity: InteractionSeverity.major,
        description: 'Risk of dangerously high potassium levels.',
      ),
      MedicineInteraction(
        interactingDrug: 'NSAIDs',
        severity: InteractionSeverity.moderate,
        description: 'May reduce blood-pressure-lowering effect and affect kidney function.',
      ),
    ],
    pregnancySafety: PregnancySafety.x,
    animationAsset: 'assets/animations/medicines/losartan.json',
    tip: 'Effectiveness builds over several weeks; do not stop just because blood pressure looks normal.',
    expiryWarning: 'Store away from moisture; discard if tablets appear discolored.',
  ),

  Medicine(
    id: 'amlodipine',
    names: {'en': 'Amlodipine'},
    descriptions: {
      'en': 'A calcium channel blocker used to treat high blood pressure and angina (chest pain).',
    },
    genericName: 'Amlodipine besylate',
    category: 'Cardiovascular',
    uses: const ['High blood pressure', 'Angina (chest pain)'],
    dosageInfo: const DosageInfo(
      typicalDose: '5 mg once daily',
      maxDailyDose: '10 mg',
      form: 'Tablet',
      frequency: 'Once daily',
      specialInstructions: 'Take at the same time each day, with or without food.',
    ),
    sideEffects: const ['Swelling in ankles/feet', 'Flushing', 'Headache', 'Dizziness'],
    warnings: const ['Rise slowly from sitting/lying to avoid dizziness.'],
    contraindications: const ['Severe low blood pressure', 'Severe aortic stenosis'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Simvastatin',
        severity: InteractionSeverity.moderate,
        description: 'May increase simvastatin levels; dose limits may apply.',
      ),
    ],
    pregnancySafety: PregnancySafety.c,
    animationAsset: 'assets/animations/medicines/amlodipine.json',
    tip: 'Ankle swelling is a common but usually harmless side effect; mention it to your doctor if bothersome.',
    expiryWarning: 'Keep in original packaging away from light and moisture.',
  ),

  // ---------------------------------------------------------------------
  // Respiratory
  // ---------------------------------------------------------------------
  Medicine(
    id: 'albuterol',
    names: {'en': 'Albuterol'},
    descriptions: {
      'en': 'A fast-acting bronchodilator inhaler used to relieve asthma and COPD symptoms.',
    },
    genericName: 'Salbutamol',
    category: 'Respiratory',
    uses: const ['Asthma attacks', 'Wheezing', 'Exercise-induced bronchospasm', 'COPD flare-ups'],
    dosageInfo: const DosageInfo(
      typicalDose: '1-2 puffs (90-180 mcg) every 4-6 hours as needed',
      maxDailyDose: 'Per physician / action plan; overuse signals worsening control',
      form: 'Metered-dose inhaler / Nebulizer solution',
      frequency: 'As needed for symptoms',
      specialInstructions: 'Shake inhaler well before use; use a spacer device if available.',
    ),
    sideEffects: const ['Rapid heartbeat', 'Tremor', 'Nervousness', 'Headache'],
    warnings: const [
      'Needing it more than twice a week may mean asthma control needs review.',
      'Seek emergency care if symptoms do not improve after use during an attack.',
    ],
    contraindications: const ['Known hypersensitivity to albuterol'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Beta-blockers',
        severity: InteractionSeverity.moderate,
        description: 'Beta-blockers may blunt the bronchodilator effect.',
      ),
    ],
    pregnancySafety: PregnancySafety.c,
    animationAsset: 'assets/animations/medicines/albuterol.json',
    tip: 'Always carry a rescue inhaler if you have diagnosed asthma.',
    expiryWarning: 'Check the dose counter; discard once empty even if it still sprays.',
  ),

  // ---------------------------------------------------------------------
  // Digestive
  // ---------------------------------------------------------------------
  Medicine(
    id: 'omeprazole',
    names: {'en': 'Omeprazole'},
    descriptions: {
      'en': 'A proton pump inhibitor (PPI) that reduces stomach acid production.',
    },
    genericName: 'Omeprazole',
    category: 'Digestive',
    uses: const ['Acid reflux (GERD)', 'Peptic ulcers', 'Heartburn'],
    dosageInfo: const DosageInfo(
      typicalDose: '20 mg once daily',
      maxDailyDose: '40 mg',
      form: 'Capsule / Tablet',
      frequency: 'Once daily before breakfast',
      specialInstructions: 'Take 30-60 minutes before the first meal of the day; swallow whole, do not crush.',
    ),
    sideEffects: const ['Headache', 'Diarrhea or constipation', 'Nausea'],
    warnings: const ['Long-term use may affect vitamin B12 and magnesium absorption.'],
    contraindications: const ['Known hypersensitivity to PPIs'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Clopidogrel',
        severity: InteractionSeverity.major,
        description: 'May reduce the antiplatelet effectiveness of clopidogrel.',
      ),
    ],
    pregnancySafety: PregnancySafety.c,
    animationAsset: 'assets/animations/medicines/omeprazole.json',
    tip: 'Best taken consistently at the same time each morning for steady acid control.',
    expiryWarning: 'Keep capsules in original blister; moisture can degrade them quickly.',
  ),

  // ---------------------------------------------------------------------
  // Mental Health
  // ---------------------------------------------------------------------
  Medicine(
    id: 'sertraline',
    names: {'en': 'Sertraline'},
    descriptions: {
      'en': 'A selective serotonin reuptake inhibitor (SSRI) used to treat depression and anxiety disorders.',
    },
    genericName: 'Sertraline hydrochloride',
    category: 'Mental Health',
    uses: const ['Depression', 'Anxiety disorders', 'OCD', 'PTSD', 'Panic disorder'],
    dosageInfo: const DosageInfo(
      typicalDose: '50 mg once daily (starting dose)',
      maxDailyDose: '200 mg (under medical supervision)',
      form: 'Tablet',
      frequency: 'Once daily, same time each day',
      specialInstructions: 'Effects build gradually over 2-6 weeks. Do not stop abruptly.',
    ),
    sideEffects: const ['Nausea', 'Sleep changes', 'Sexual side effects', 'Initial increase in anxiety'],
    warnings: const [
      'Never stop abruptly — taper under medical supervision.',
      'Monitor for mood changes, especially in the first weeks of treatment.',
    ],
    contraindications: const ['Concurrent MAOI use', 'Known hypersensitivity'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'MAOIs',
        severity: InteractionSeverity.contraindicated,
        description: 'Risk of life-threatening serotonin syndrome; must not be combined.',
      ),
      MedicineInteraction(
        interactingDrug: 'NSAIDs',
        severity: InteractionSeverity.moderate,
        description: 'May increase bleeding risk when combined.',
      ),
    ],
    pregnancySafety: PregnancySafety.c,
    animationAsset: 'assets/animations/medicines/sertraline.json',
    tip: 'This is not a fast-acting medicine — consistent daily use over weeks is key to seeing benefit.',
    expiryWarning: 'Store at room temperature; keep out of reach of children.',
  ),

  // ---------------------------------------------------------------------
  // Diabetes
  // ---------------------------------------------------------------------
  Medicine(
    id: 'metformin',
    names: {'en': 'Metformin'},
    descriptions: {
      'en': 'A first-line oral medicine for type 2 diabetes that lowers blood sugar production by the liver.',
    },
    genericName: 'Metformin hydrochloride',
    category: 'Diabetes',
    uses: const ['Type 2 diabetes management', 'PCOS (off-label, physician-directed)'],
    dosageInfo: const DosageInfo(
      typicalDose: '500 mg twice daily with meals (titrated up)',
      maxDailyDose: '2000-2550 mg',
      form: 'Tablet / Extended-release tablet',
      frequency: 'With meals, 1-2 times daily',
      specialInstructions: 'Take with food to reduce stomach upset.',
    ),
    sideEffects: const ['Stomach upset', 'Diarrhea', 'Metallic taste', 'Vitamin B12 deficiency (long-term)'],
    warnings: const [
      'Temporarily stop before procedures using contrast dye, per physician guidance.',
      'Rare risk of lactic acidosis in kidney impairment.',
    ],
    contraindications: const ['Severe kidney disease', 'Acute or unstable heart failure'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Contrast dye (imaging)',
        severity: InteractionSeverity.major,
        description: 'Increases risk of lactic acidosis; usually paused around imaging procedures.',
      ),
    ],
    pregnancySafety: PregnancySafety.b,
    animationAsset: 'assets/animations/medicines/metformin.json',
    tip: 'Taking it with food greatly reduces the chance of stomach upset.',
    expiryWarning: 'Store in a cool, dry place; discard expired tablets.',
  ),

  Medicine(
    id: 'insulin',
    names: {'en': 'Insulin'},
    descriptions: {
      'en': 'An injectable hormone used to control blood sugar in type 1 and advanced type 2 diabetes.',
    },
    genericName: 'Human insulin / insulin analogs',
    category: 'Diabetes',
    uses: const ['Type 1 diabetes', 'Type 2 diabetes (advanced)', 'Gestational diabetes (as prescribed)'],
    dosageInfo: const DosageInfo(
      typicalDose: 'Individualized based on blood sugar, weight, and diet',
      maxDailyDose: 'Individualized by physician',
      form: 'Injection (pen/vial) or insulin pump',
      frequency: 'Varies: rapid-acting with meals, long-acting once/twice daily',
      specialInstructions: 'Rotate injection sites; store unopened vials refrigerated.',
    ),
    sideEffects: const ['Low blood sugar (hypoglycemia)', 'Weight gain', 'Injection site reactions'],
    warnings: const [
      'Always carry a fast-acting sugar source in case of hypoglycemia.',
      'Never skip doses without medical guidance — can lead to dangerously high blood sugar.',
    ],
    contraindications: const ['Episodes of hypoglycemia not yet resolved'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Alcohol',
        severity: InteractionSeverity.moderate,
        description: 'Can increase the risk and mask symptoms of low blood sugar.',
      ),
      MedicineInteraction(
        interactingDrug: 'Beta-blockers',
        severity: InteractionSeverity.moderate,
        description: 'May mask the warning signs of hypoglycemia.',
      ),
    ],
    pregnancySafety: PregnancySafety.b,
    animationAsset: 'assets/animations/medicines/insulin.json',
    tip: 'Learn to recognize your personal early signs of low blood sugar — shakiness, sweating, confusion.',
    expiryWarning: 'In-use pens/vials typically expire 28-42 days after first use even if refrigerated.',
  ),

  // ---------------------------------------------------------------------
  // Allergy
  // ---------------------------------------------------------------------
  Medicine(
    id: 'loratadine',
    names: {'en': 'Loratadine'},
    descriptions: {
      'en': 'A non-drowsy, second-generation antihistamine used to relieve allergy symptoms.',
    },
    genericName: 'Loratadine',
    category: 'Allergy',
    uses: const ['Seasonal allergies', 'Hives (urticaria)', 'Hay fever', 'Itchy/watery eyes'],
    dosageInfo: const DosageInfo(
      typicalDose: '10 mg once daily',
      maxDailyDose: '10 mg (adults); lower for children by weight/age',
      form: 'Tablet / Syrup / Dissolving tablet',
      frequency: 'Once daily',
      specialInstructions: 'Can be taken with or without food.',
    ),
    sideEffects: const ['Headache', 'Dry mouth', 'Fatigue (uncommon)'],
    warnings: const ['Use caution with liver impairment — dose adjustment may be needed.'],
    contraindications: const ['Known hypersensitivity to loratadine'],
    interactions: const [
      MedicineInteraction(
        interactingDrug: 'Alcohol',
        severity: InteractionSeverity.minor,
        description: 'May slightly increase drowsiness in sensitive individuals.',
      ),
    ],
    pregnancySafety: PregnancySafety.b,
    animationAsset: 'assets/animations/medicines/loratadine.json',
    tip: 'One of the least sedating antihistamines, suitable for daytime use.',
    expiryWarning: 'Discard syrup that has changed color or smell.',
  ),
];

/// Convenience lookup by id.
Medicine? findMedicineById(String id) {
  try {
    return medicineDatabase.firstWhere((m) => m.id == id);
  } catch (_) {
    return null;
  }
}

/// Convenience lookup by category.
List<Medicine> medicinesByCategory(String category) {
  return medicineDatabase.where((m) => m.category == category).toList();
}