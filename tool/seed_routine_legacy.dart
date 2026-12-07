// The first version of the routine seed (sleep at 21:30), replaced by the
// schedule in .kiro/specs/lifeos-v1-polish/requirements.md, Appendix A.
//
// Kept only so `seed_routine.dart --replace-previous-seed` can find the rows
// it inserted (ids are UUID v5 of this content) and deactivate them. Do not
// edit: changing a value changes its id.

import 'seed_routine_data.dart';

const _monToFri = {1, 2, 3, 4, 5};
const _tueThuFri = {2, 4, 5};

const legacySeedScheduleEntries = <SeedScheduleEntry>[
  SeedScheduleEntry(_monToFri, '06:00', '06:20', 'Wake up, personal hygiene'),
  SeedScheduleEntry(
    _monToFri,
    '06:20',
    '06:50',
    'English: new material',
    '25-30 minutes.',
  ),
  SeedScheduleEntry(
    _monToFri,
    '06:50',
    '07:30',
    'Breakfast, prepare food and work items',
  ),
  SeedScheduleEntry(_monToFri, '07:40', '08:00', 'Travel to the office'),
  SeedScheduleEntry(
    _monToFri,
    '08:00',
    '12:00',
    'Main work',
    'Listen to English during suitable tasks.',
  ),
  SeedScheduleEntry(
    _monToFri,
    '12:00',
    '13:00',
    'Lunch and rest',
    'Optionally read 15 minutes.',
  ),
  SeedScheduleEntry(
    {1},
    '13:00',
    '17:35',
    'Main work',
    'Code the personal project in suitable free time.',
  ),
  SeedScheduleEntry(
    {3},
    '13:00',
    '17:00',
    'Main work',
    'Finish on time on purpose.',
  ),
  SeedScheduleEntry(
    _tueThuFri,
    '13:00',
    '18:00',
    'Main work',
    'If there is suitable free time, 30-45 minutes on the personal project.',
  ),
  SeedScheduleEntry(_tueThuFri, '18:00', '18:20', 'Travel home'),
  SeedScheduleEntry({1}, '17:35', '18:00', 'Travel to the pitch'),
  SeedScheduleEntry({1}, '18:00', '19:30', 'Football'),
  SeedScheduleEntry({1}, '19:30', '20:15', 'Dinner, shower'),
  SeedScheduleEntry({1}, '20:15', '20:35', 'Prepare meals for Tuesday'),
  SeedScheduleEntry({1}, '20:35', '21:00', 'Reading, relax'),
  SeedScheduleEntry({2}, '18:20', '19:00', 'Dinner, rest'),
  SeedScheduleEntry({2}, '19:00', '20:30', 'Code extension/app/web'),
  SeedScheduleEntry({2}, '20:30', '20:50', 'Reading'),
  SeedScheduleEntry({2}, '20:50', '21:15', 'Prepare meals for Wednesday'),
  SeedScheduleEntry({3}, '17:00', '17:30', 'Travel to the court'),
  SeedScheduleEntry({3}, '17:30', '19:30', 'Badminton'),
  SeedScheduleEntry({3}, '19:30', '20:15', 'Dinner, shower'),
  SeedScheduleEntry({3}, '20:15', '20:35', 'Prepare meals for Thursday'),
  SeedScheduleEntry({3}, '20:35', '21:00', 'Rest, light reading'),
  SeedScheduleEntry({4}, '18:20', '19:00', 'Dinner, rest'),
  SeedScheduleEntry(
    {4},
    '19:00',
    '20:15',
    'Content: script, film or edit video',
    'TikTok/YouTube.',
  ),
  SeedScheduleEntry({4}, '20:15', '20:35', 'Reading'),
  SeedScheduleEntry({4}, '20:35', '21:00', 'Prepare meals for Friday'),
  SeedScheduleEntry({5}, '18:20', '18:50', 'Light snack, rest'),
  SeedScheduleEntry({5}, '18:50', '19:30', 'Light run or strength training'),
  SeedScheduleEntry({5}, '19:30', '20:15', 'Shower, dinner'),
  SeedScheduleEntry(
    {5},
    '20:15',
    '21:00',
    'Relax, reading',
    'Coding is not required. Prefer rest.',
  ),
  SeedScheduleEntry({6}, '06:00', '07:40', 'Morning routine, English'),
  SeedScheduleEntry({6}, '08:00', '12:00', 'Office work'),
  SeedScheduleEntry({6}, '12:00', '13:30', 'Lunch and rest'),
  SeedScheduleEntry(
    {6},
    '13:30',
    '16:00',
    'Code personal product',
    'Deep focus.',
  ),
  SeedScheduleEntry({6}, '16:00', '17:00', 'Light exercise or rest'),
  SeedScheduleEntry({6}, '17:00', '18:00', 'Film or finish content'),
  SeedScheduleEntry({7}, '06:30', '08:00', 'Sleep in, breakfast, relax'),
  SeedScheduleEntry(
    {7},
    '08:00',
    '09:00',
    'Walk or light exercise',
    'Optional.',
  ),
  SeedScheduleEntry({7}, '09:00', '10:00', 'Reading, review English'),
  SeedScheduleEntry(
    {7},
    '10:00',
    '11:30',
    'Prepare food and meals for the week',
  ),
  SeedScheduleEntry({7}, '11:30', '14:00', 'Lunch and rest'),
  SeedScheduleEntry({7}, '14:00', '15:00', 'Review the past week'),
  SeedScheduleEntry({7}, '15:00', '17:00', 'Free time'),
  SeedScheduleEntry(
    {7},
    '17:00',
    '18:00',
    'Prepare clothes and items for the new week',
  ),
];

const legacySeedHabits = <SeedHabit>[
  SeedHabit('English', {1, 2, 3, 4, 5, 6, 7}, 'Learn new material or review.'),
  SeedHabit('Read a book', {1, 2, 3, 4, 5, 7}, '10-15 minutes or more.'),
  SeedHabit('Exercise', {1, 3, 5}, 'Football, badminton, strength training.'),
  SeedHabit('Code personal project', {2, 6}),
  SeedHabit('Create content', {4, 6}, 'Script, film or edit video.'),
  SeedHabit('Prepare meals', {1, 2, 3, 4, 7}, 'For the next day or the week.'),
  SeedHabit('Go to bed on time', {1, 2, 3, 4, 7}, 'Target 21:30.'),
];
