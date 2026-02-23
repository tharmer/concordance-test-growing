let users = [];
let nextId = 1;

module.exports = {
  findById: (id) => users.find(u => u.id === Number(id)) || null,
  create: (data) => {
    const user = { id: nextId++, ...data, createdAt: new Date().toISOString() };
    users.push(user);
    return user;
  },
  update: (id, data) => {
    const idx = users.findIndex(u => u.id === Number(id));
    if (idx === -1) throw Object.assign(new Error('User not found'), { status: 404 });
    users[idx] = { ...users[idx], ...data };
    return users[idx];
  },
  remove: (id) => {
    users = users.filter(u => u.id !== Number(id));
  },
};

// Pagination support
module.exports.list = (page = 1, limit = 20) => {
  const start = (page - 1) * limit;
  return { users: users.slice(start, start + limit), total: users.length };
};
