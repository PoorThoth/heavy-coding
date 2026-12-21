import { test } from 'node:test';
import { add, multiply } from '../src/math.js';
import assert from 'node:assert';

test('add', () => {
  assert.equal(add(1, 2), 3);
});

test('multiply', () => {
  assert.equal(multiply(2, 3), 6);
});
