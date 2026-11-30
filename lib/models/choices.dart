/// Pilihan dropdown, sama dengan `main/models.py` di backend Django.
///
/// Kunci adalah nilai yang disimpan server, nilai adalah label tampilan.
const experienceCategories = <String, String>{
  'internship': 'Internship',
  'research': 'Research',
  'volunteer': 'Volunteer',
  'part-time': 'Part-Time',
  'full-time': 'Full-Time',
  'freelance': 'Freelance',
};

/// Nilai awal kategori Experience (default model Django).
const defaultExperienceCategory = 'full-time';

const achievementLevels = <String, String>{
  'school': 'School',
  'regional': 'Regional',
  'national': 'National',
  'international': 'International',
};

/// Nilai awal level Achievement (default model Django).
const defaultAchievementLevel = 'school';
