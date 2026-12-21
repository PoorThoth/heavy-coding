import { test } from 'node:test';
import { add } from '../src/math.js';
import assert from 'node:assert';

test('add', () => {
  assert.equal(add(1, 2), 3);
});
