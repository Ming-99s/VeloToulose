// Makes API responses use the same keys as the Flutter DTOs, e.g. `_id` → `rideId`.
export function jsonWithId(idField, extraTransform) {
  return {
    virtuals: false,
    versionKey: false,
    transform(_doc, ret) {
      ret[idField] = String(ret._id);
      delete ret._id;
      if (extraTransform) extraTransform(ret);
      return ret;
    },
  };
}
