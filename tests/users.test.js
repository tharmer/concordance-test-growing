const userService = require('../src/services/userService');

describe('User Service', () => {
  test('creates a user', () => {
    const user = userService.create({ name: 'Alice', email: 'alice@test.com' });
    expect(user).toHaveProperty('id');
    expect(user.name).toBe('Alice');
  });

  test('finds user by id', () => {
    const user = userService.create({ name: 'Bob', email: 'bob@test.com' });
    const found = userService.findById(user.id);
    expect(found.name).toBe('Bob');
  });

  test('returns null for missing user', () => {
    expect(userService.findById(9999)).toBeNull();
  });

  test('updates a user', () => {
    const user = userService.create({ name: 'Carol', email: 'carol@test.com' });
    const updated = userService.update(user.id, { name: 'Caroline' });
    expect(updated.name).toBe('Caroline');
  });

  test('deletes a user', () => {
    const user = userService.create({ name: 'Dave', email: 'dave@test.com' });
    userService.remove(user.id);
    expect(userService.findById(user.id)).toBeNull();
  });
});

describe('Pagination', () => {
  test('lists users with pagination', () => {
    const result = require('../src/services/userService').list(1, 10);
    expect(result).toHaveProperty('total');
    expect(result).toHaveProperty('users');
  });
});

describe('Email Validation', () => {
  const { validateEmail } = require('../src/validators/email');
  test('accepts valid email', () => expect(validateEmail('a@b.com')).toBe(true));
  test('rejects invalid email', () => expect(validateEmail('invalid')).toBe(false));
});
