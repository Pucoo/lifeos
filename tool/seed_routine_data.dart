// The personal weekly schedule from
// .kiro/specs/lifeos-v1-polish/requirements.md, Appendix A, as seed data.
//
// Weekdays use the ISO convention: Monday = 1 ... Sunday = 7. Times are
// local "HH:mm" strings. Blocks with the same time and title on several days
// are one entry with several weekdays. Wake-up and bedtime are not separate
// entries: the first and last block of each day already cover them.

/// One recurring schedule entry, repeated on each of [weekdays].
class SeedScheduleEntry {
  const SeedScheduleEntry(
    this.weekdays,
    this.start,
    this.end,
    this.title, [
    this.description,
  ]);

  final Set<int> weekdays;
  final String start;
  final String end;
  final String title;
  final String? description;
}

/// One habit with the weekdays it is scheduled on.
class SeedHabit {
  const SeedHabit(this.name, this.weekdays, [this.description]);

  final String name;
  final Set<int> weekdays;
  final String? description;
}

const _monToFri = {1, 2, 3, 4, 5};
const _monToThu = {1, 2, 3, 4};
const _sportsDays = {1, 3};
const _tueThu = {2, 4};
const _tueThuFri = {2, 4, 5};
const _weekend = {6, 7};

const seedScheduleEntries = <SeedScheduleEntry>[
  // Morning, Monday to Friday.
  SeedScheduleEntry(_monToFri, '06:00', '06:30', 'Wake up, personal hygiene'),
  SeedScheduleEntry(_monToFri, '06:30', '07:00', 'English'),
  SeedScheduleEntry(_monToThu, '07:00', '07:40', 'Breakfast, get ready'),
  SeedScheduleEntry(_monToThu, '07:40', '08:00', 'Travel'),
  SeedScheduleEntry({5}, '07:00', '08:00', 'Breakfast, get ready, travel'),
  SeedScheduleEntry(_monToFri, '08:00', '12:00', 'Work'),
  SeedScheduleEntry(_monToFri, '12:00', '13:00', 'Lunch, rest'),

  // Afternoon work ends earlier on sports days.
  SeedScheduleEntry({1}, '13:00', '17:30', 'Work'),
  SeedScheduleEntry({3}, '13:00', '17:00', 'Work'),
  SeedScheduleEntry(_tueThuFri, '13:00', '18:00', 'Work'),

  // Monday: football. Wednesday: badminton.
  SeedScheduleEntry({1}, '17:30', '18:00', 'Travel, get ready'),
  SeedScheduleEntry({1}, '18:00', '19:30', 'Football'),
  SeedScheduleEntry({3}, '17:00', '17:30', 'Travel, get ready'),
  SeedScheduleEntry({3}, '17:30', '19:30', 'Badminton'),
  SeedScheduleEntry(_sportsDays, '19:30', '20:15', 'Home, shower, dinner'),
  SeedScheduleEntry(
    _sportsDays,
    '20:15',
    '20:45',
    'Daily meal prep',
    'For the next day.',
  ),
  SeedScheduleEntry(_sportsDays, '20:45', '21:15', 'Rest'),
  SeedScheduleEntry(_sportsDays, '21:15', '21:45', 'Light reading'),
  SeedScheduleEntry(
    _sportsDays,
    '21:45',
    '22:30',
    'Prepare for tomorrow, relax',
  ),

  // Tuesday: coding. Thursday: content. Friday: wrap-up.
  SeedScheduleEntry(_tueThuFri, '18:00', '18:30', 'Travel'),
  SeedScheduleEntry(_tueThuFri, '18:30', '19:00', 'Dinner'),
  SeedScheduleEntry(
    _tueThu,
    '19:00',
    '19:30',
    'Daily meal prep',
    'For the next day.',
  ),
  SeedScheduleEntry({2}, '19:30', '20:45', 'Coding / LifeOS'),
  SeedScheduleEntry(
    {4},
    '19:30',
    '20:45',
    'Content: TikTok / YouTube',
    'Ideas, script or editing.',
  ),
  SeedScheduleEntry(_tueThu, '20:45', '21:15', 'Reading'),
  SeedScheduleEntry(_tueThu, '21:15', '22:00', 'Free time'),
  SeedScheduleEntry(_tueThu, '22:00', '22:30', 'Prepare for tomorrow'),
  SeedScheduleEntry(
    {5},
    '19:00',
    '19:30',
    'Daily meal prep',
    'For Saturday, if needed.',
  ),
  SeedScheduleEntry({5}, '19:30', '20:00', 'Review the work week'),
  SeedScheduleEntry({5}, '20:00', '22:30', 'Entertainment, rest'),

  // Bedtime, Monday to Friday (sleep at 23:00).
  SeedScheduleEntry(_monToFri, '22:30', '23:00', 'Get ready for bed'),

  // Saturday: flexible.
  SeedScheduleEntry(_weekend, '06:00', '07:00', 'Wake up, breakfast'),
  SeedScheduleEntry(
    {6},
    '07:00',
    '12:00',
    'Work if needed / personal learning',
    'On a work morning, do not move personal activities to the afternoon. '
        'Prefer rest.',
  ),
  SeedScheduleEntry({6}, '12:00', '13:30', 'Lunch, rest'),
  SeedScheduleEntry({6}, '13:30', '18:00', 'Personal time, relax'),
  SeedScheduleEntry({6}, '18:00', '18:30', 'Dinner'),
  SeedScheduleEntry(
    {6},
    '18:30',
    '19:00',
    'Prepare food for Sunday',
    'If needed.',
  ),
  SeedScheduleEntry({6}, '19:00', '22:30', 'Free time, entertainment'),

  // Sunday: reset for the new week.
  SeedScheduleEntry({7}, '07:00', '09:00', 'Reading / personal activities'),
  SeedScheduleEntry({7}, '09:00', '11:00', 'Learning or creating', 'Optional.'),
  SeedScheduleEntry({7}, '11:00', '13:30', 'Lunch, rest'),
  SeedScheduleEntry({7}, '13:30', '17:00', 'Personal time, rest'),
  SeedScheduleEntry({7}, '17:00', '18:00', 'Check food, prepare ingredients'),
  SeedScheduleEntry({7}, '18:00', '18:45', 'Dinner'),
  SeedScheduleEntry({7}, '18:45', '19:15', 'Daily meal prep', 'For Monday.'),
  SeedScheduleEntry({7}, '19:15', '20:00', 'Weekly Review'),
  SeedScheduleEntry({7}, '20:00', '20:30', 'Plan the new week'),
  SeedScheduleEntry({7}, '20:30', '22:30', 'Relax'),
];

const seedHabits = <SeedHabit>[
  SeedHabit('English', _monToFri, '06:30-07:00.'),
  SeedHabit('Reading', {1, 2, 3, 4, 5, 6, 7}, '15-30 minutes.'),
  SeedHabit('Daily meal prep', {1, 2, 3, 4, 5, 7}, 'For the next day.'),
];
