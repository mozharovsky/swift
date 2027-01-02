#ifndef TEST_INTEROP_CXX_CLASS_INPUTS_RETURNS_PADDED_CLASS_H
#define TEST_INTEROP_CXX_CLASS_INPUTS_RETURNS_PADDED_CLASS_H

struct Empty {};

struct StartsWithEmpty {
  Empty empty;
  alignas(8) float x;
  char y;
};

inline StartsWithEmpty makeStartsWithEmpty() {
  StartsWithEmpty result;
  result.x = 1;
  result.y = 2;
  return result;
}

inline bool callStartsWithEmpty(StartsWithEmpty (*_Nonnull function)()) {
  StartsWithEmpty result = function();
  return result.x == 1 && result.y == 2;
}

#endif // TEST_INTEROP_CXX_CLASS_INPUTS_RETURNS_PADDED_CLASS_H
