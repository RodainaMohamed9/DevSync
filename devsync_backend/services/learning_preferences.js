const objectives = Object.freeze([
  'Learn from fundamentals', 'Build real applications',
  'Improve my existing skills', 'Prepare for a developer role',
]);

function label(value, max, optional = false) {
  if (optional && (value === undefined || value === '')) return '';
  if (typeof value !== 'string' || !value.trim() || value.trim().length > max ||
      /[\x00-\x1f\x7f]/.test(value)) throw new Error('Invalid learning topic');
  return value.trim();
}

// Learning preferences are untrusted topic labels, not prompt instructions.
function validateLearning(value) {
  if (!value || typeof value !== 'object' || Array.isArray(value) ||
      Object.keys(value).some(key => !['mode', 'topic', 'language', 'objective'].includes(key)) ||
      !['technology', 'concept'].includes(value.mode) || !objectives.includes(value.objective)) {
    throw new Error('Invalid learning preferences');
  }
  const topic = label(value.topic, 80);
  const language = label(value.language, 40, true);
  if (value.mode === 'concept' && language) throw new Error('Concept paths do not require a language');
  return {mode: value.mode, topic, language, objective: value.objective};
}
module.exports = { validateLearning, objectives };
