/**
 * Minimal server-side mirror of a few procedures from
 * lib/data/medical_procedures_database.dart, in the exact JSON shape
 * expected by MedicalProcedure.fromJson() on the Flutter side.
 *
 * In production this would be generated from (or replaced by) the same
 * medically-reviewed source of truth as the mobile app's bundled
 * database, rather than hand-duplicated.
 */
const DISCLAIMER =
  'This is educational information only and is not a substitute for ' +
  'professional medical care. In a real emergency, call 108 (India) or ' +
  'your local emergency number immediately.';

module.exports = {
  cpr: {
    id: 'cpr',
    title: 'CPR (Cardiopulmonary Resuscitation)',
    description:
      'Life-saving chest compressions and rescue breaths for someone who is unresponsive and not breathing normally.',
    category: 'Emergency',
    severity: 'critical',
    professionalHelpRequired: true,
    disclaimer: DISCLAIMER,
    keywords: ['cpr', 'not breathing', 'cardiac arrest', 'unconscious', 'no pulse'],
    prerequisites: ['Person is unresponsive', 'Person is not breathing normally'],
    requiredItems: ['Flat firm surface', 'AED if available'],
    steps: [
      {
        id: 'cpr_1',
        stepNumber: 1,
        title: 'Check responsiveness & call for help',
        description:
          "Tap the person's shoulders and shout to check for a response. If unresponsive, call emergency services (108) immediately.",
        animationAsset: 'assets/animations/cpr/step1_check.json',
        durationSeconds: 15,
        warnings: ['Do not delay calling emergency services.'],
        tips: [],
      },
      {
        id: 'cpr_2',
        stepNumber: 2,
        title: 'Begin chest compressions',
        description:
          'Place the heel of one hand on the center of the chest, other hand on top. Push hard and fast, at least 5 cm deep, at 100-120 per minute.',
        animationAsset: 'assets/animations/cpr/step3_compressions.json',
        durationSeconds: 120,
        warnings: ['Allow full chest recoil between compressions.'],
        tips: [],
      },
    ],
  },
  choking: {
    id: 'choking',
    title: 'Choking (Heimlich Maneuver)',
    description:
      'Steps to help a conscious adult or child who is choking and cannot breathe, cough, or speak.',
    category: 'Emergency',
    severity: 'critical',
    professionalHelpRequired: true,
    disclaimer: DISCLAIMER,
    keywords: ['choking', 'heimlich', 'airway blocked'],
    prerequisites: ['Person is conscious', 'Person cannot cough, speak, or breathe'],
    requiredItems: [],
    steps: [
      {
        id: 'choking_1',
        stepNumber: 1,
        title: 'Confirm choking & call for help',
        description: 'Ask "Are you choking?" If they nod and cannot speak, call 108.',
        animationAsset: 'assets/animations/choking/step1_confirm.json',
        durationSeconds: 10,
        warnings: [],
        tips: [],
      },
      {
        id: 'choking_3',
        stepNumber: 2,
        title: 'Give 5 abdominal thrusts',
        description:
          'Stand behind the person, make a fist above the navel, grasp with your other hand, and pull sharply inward and upward 5 times.',
        animationAsset: 'assets/animations/choking/step3_thrusts.json',
        durationSeconds: 20,
        warnings: ['Use gentler chest thrusts instead for pregnant or very obese individuals.'],
        tips: [],
      },
    ],
  },
};
