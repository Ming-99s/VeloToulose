// Single source of truth for prices. The Flutter app only displays these.

export const UNLOCK_FEE = 2.5; // €, waived when the user has a valid pass
export const FREE_MINUTES = 30; // first 30 minutes of every ride are free
export const OVERTIME_RATE_PER_MINUTE = 0.05; // € per minute after FREE_MINUTES

const HOUR = 60 * 60 * 1000;
const DAY = 24 * HOUR;

// Keyed by the PassType enum names used in Flutter (lib/core/enum/pass_type.dart).
export const PASS_PLANS = {
  daily: {
    type: 'daily',
    title: 'Day Pass',
    period: '/24h',
    price: 2,
    validityMs: 24 * HOUR,
    features: [
      'No unlock fee all day',
      'First 30 min free per trip',
      'Overtime €0.05/min after 30 min',
    ],
  },
  monthly: {
    type: 'monthly',
    title: 'Monthly Pass',
    period: '/mo',
    price: 29,
    validityMs: 30 * DAY,
    features: [
      'No unlock fee all month',
      'First 30 min free per trip',
      'Overtime €0.05/min after 30 min',
    ],
  },
  annual: {
    type: 'annual',
    title: 'Year Pass',
    period: '/yr',
    price: 299,
    validityMs: 365 * DAY,
    badge: 'BEST VALUE',
    features: [
      'No unlock fee all year',
      'First 30 min free per trip',
      'Overtime €0.05/min after 30 min',
      'Full theft insurance included',
    ],
  },
};
