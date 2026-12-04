import jwt from 'jsonwebtoken';
import { HttpError } from '../utils/httpError.js';

const TOKEN_TTL = '7d';

export function signToken(userId) {
  return jwt.sign({ sub: userId }, process.env.JWT_SECRET, { expiresIn: TOKEN_TTL });
}

/** Requires `Authorization: Bearer <token>`. Sets req.userId. */
export function requireAuth(req, _res, next) {
  const header = req.headers.authorization ?? '';
  const [scheme, token] = header.split(' ');
  if (scheme !== 'Bearer' || !token) throw new HttpError(401, 'Login required');
  try {
    req.userId = jwt.verify(token, process.env.JWT_SECRET).sub;
  } catch {
    throw new HttpError(401, 'Session expired, please log in again');
  }
  next();
}
