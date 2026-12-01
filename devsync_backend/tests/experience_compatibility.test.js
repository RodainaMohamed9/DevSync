const test = require('node:test');
const assert = require('node:assert/strict');
const { calculateMatch } = require('../services/matching_service');
const { publicProfile } = require('../services/public_profile');

test('mid-level and senior are correctly published and used in project matching', () => {
  const base = { displayName: 'Developer', username: 'dev', skills: ['Dart'] };
  const project = { projectId: 'p', difficulty: 'Advanced', requiredSkills: ['Dart'] };
  const mid = publicProfile('u', { ...base, level: 'Mid-level' });
  const senior = publicProfile('u', { ...base, level: 'Senior' });
  assert.equal(mid.level, 'Intermediate');
  assert.equal(senior.level, 'Advanced');
  assert.equal(calculateMatch(mid, project).score, 94);
  assert.equal(calculateMatch(senior, project).score, 100);
});
