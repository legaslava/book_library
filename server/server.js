// json-server + авторизація з JWT-подібним токеном
const path = require('path');
const crypto = require('crypto');
const jsonServer = require('json-server');

const PORT = process.env.PORT || 3000;
// Лише для навчального проєкту. У реальному сервісі секрет не зберігають у коді.
const SECRET = process.env.SECRET || 'study-project-secret';
const TOKEN_TTL = 7 * 24 * 60 * 60; // секунди

const server = jsonServer.create();
const router = jsonServer.router(path.join(__dirname, 'db.json'));
const db = router.db;

const sign = (data) =>
  crypto.createHmac('sha256', SECRET).update(data).digest('base64url');
const encode = (obj) => Buffer.from(JSON.stringify(obj)).toString('base64url');

function createToken(userId) {
  const exp = Math.floor(Date.now() / 1000) + TOKEN_TTL;
  const data = `${encode({ alg: 'HS256', typ: 'JWT' })}.${encode({ sub: userId, exp })}`;
  return `${data}.${sign(data)}`;
}

function verifyToken(token) {
  const parts = (token || '').split('.');
  if (parts.length !== 3) return null;
  const expected = Buffer.from(sign(`${parts[0]}.${parts[1]}`));
  const actual = Buffer.from(parts[2]);
  if (expected.length !== actual.length || !crypto.timingSafeEqual(expected, actual)) return null;
  const payload = JSON.parse(Buffer.from(parts[1], 'base64url').toString());
  return payload.exp > Date.now() / 1000 ? payload : null;
}

const hash = (password, salt) => crypto.scryptSync(password, salt, 64).toString('hex');
const publicUser = (u) => ({ id: u.id, name: u.name, email: u.email });
const authResponse = (u) => ({ token: createToken(u.id), user: publicUser(u) });
const fail = (res, code, message) => res.status(code).json({ message });
const text = (value) => (typeof value === 'string' ? value.trim() : '');

server.use(jsonServer.defaults());
server.use(jsonServer.bodyParser);

server.post('/register', (req, res) => {
  const name = text(req.body.name);
  const email = text(req.body.email).toLowerCase();
  const password = typeof req.body.password === 'string' ? req.body.password : '';
  if (!name || !/^\S+@\S+\.\S+$/.test(email) || password.length < 6) {
    return fail(res, 400, "Вкажіть ім'я, коректний email та пароль (від 6 символів)");
  }
  if (db.get('users').find({ email }).value()) {
    return fail(res, 409, 'Користувач з таким email вже існує');
  }
  const salt = crypto.randomBytes(16).toString('hex');
  const user = { id: Date.now(), name, email, salt, passwordHash: hash(password, salt) };
  db.get('users').push(user).write();
  res.status(201).json(authResponse(user));
});

server.post('/login', (req, res) => {
  const email = text(req.body.email).toLowerCase();
  const password = typeof req.body.password === 'string' ? req.body.password : '';
  const user = db.get('users').find({ email }).value();
  if (!user || hash(password, user.salt) !== user.passwordHash) {
    return fail(res, 401, 'Неправильний email або пароль');
  }
  res.json(authResponse(user));
});

// Далі доступ тільки з токеном і тільки до власних записів /mybooks
server.use((req, res, next) => {
  let payload = null;
  try {
    payload = verifyToken((req.headers.authorization || '').replace(/^Bearer /, ''));
  } catch (_) {}
  if (!payload) return fail(res, 401, 'Потрібна авторизація');

  const match = req.path.match(/^\/mybooks(?:\/(\d+))?\/?$/);
  if (!match) return fail(res, 404, 'Не знайдено');
  const id = match[1] ? Number(match[1]) : null;
  const userId = payload.sub;

  if (id !== null) {
    const entry = db.get('mybooks').find({ id }).value();
    if (!entry || entry.userId !== userId) return fail(res, 404, 'Запис не знайдено');
  }

  // Параметри клієнта відкидаються (щоб _expand не віддав дані користувача)
  req.query = id === null && req.method === 'GET' ? { userId: String(userId) } : {};

  if (['POST', 'PUT', 'PATCH'].includes(req.method)) {
    const body = req.body;
    if (body.rating !== undefined &&
        !(Number.isInteger(body.rating) && body.rating >= 0 && body.rating <= 5)) {
      return fail(res, 400, 'Оцінка має бути від 1 до 5 (0 - без оцінки)');
    }
    if (body.status !== undefined && !['read', 'want'].includes(body.status)) {
      return fail(res, 400, 'Невідомий статус');
    }
    if (req.method === 'POST') {
      if (id !== null || !text(body.bookKey) || !text(body.title) || !body.status) {
        return fail(res, 400, 'Некоректні дані книги');
      }
      if (db.get('mybooks').find({ userId, bookKey: body.bookKey }).value()) {
        return fail(res, 409, 'Ця книга вже є у бібліотеці');
      }
      delete body.id;
    }
    // PUT замінює запис повністю, тому дозволяємо лише PATCH
    if (req.method === 'PUT') return fail(res, 405, 'Використовуйте PATCH');
    if (req.method === 'PATCH') delete body.bookKey;
    body.userId = userId;
  }
  next();
});

server.use(router);
server.listen(PORT, () => console.log(`Сервер запущено: http://localhost:${PORT}`));
