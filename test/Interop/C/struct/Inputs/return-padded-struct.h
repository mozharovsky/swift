#ifndef TEST_INTEROP_C_STRUCT_INPUTS_RETURN_PADDED_STRUCT_H
#define TEST_INTEROP_C_STRUCT_INPUTS_RETURN_PADDED_STRUCT_H

// Most of these structs have more or less padding before a field than the
// alignment of the field asks for.

struct Inner {
  float a;
  char b;
};

struct Nested {
  struct Inner inner;
  char c;
};

struct Aligned {
  int a;
  int b __attribute__((aligned(8)));
};

struct __attribute__((packed)) Packed {
  char a;
  double b;
};

struct Late {
  int : 32;
  int : 32;
  float a;
  float b;
};

struct __attribute__((aligned(16))) Wide {
  float a;
  float b;
  float c;
  float d;
};

#define DEFINE_FUNCTIONS(Type, isExpected, ...)                                \
  static inline struct Type make##Type(void) {                                 \
    return (struct Type)__VA_ARGS__;                                           \
  }                                                                            \
  static inline _Bool is##Type(struct Type value) { return isExpected; }       \
  static inline _Bool call##Type(struct Type (*_Nonnull function)(void)) {     \
    return is##Type(function());                                               \
  }

DEFINE_FUNCTIONS(Nested,
                 value.inner.a == 1 && value.inner.b == 2 && value.c == 3,
                 {{1, 2}, 3})
DEFINE_FUNCTIONS(Aligned, value.a == 1 && value.b == 2, {1, 2})
DEFINE_FUNCTIONS(Packed, value.a == 1 && value.b == 2, {1, 2})
DEFINE_FUNCTIONS(Wide,
                 value.a == 1 && value.b == 2 && value.c == 3 && value.d == 4,
                 {1, 2, 3, 4})
DEFINE_FUNCTIONS(Late, value.a == 1 && value.b == 2, {1, 2})

#if defined(__aarch64__)
typedef _Float16 Half3 __attribute__((ext_vector_type(3)));

// A vector of three elements has the size of four.
struct Vectors {
  Half3 a, b;
};

DEFINE_FUNCTIONS(Vectors,
                 value.a.x == 1 && value.a.y == 2 && value.a.z == 3 &&
                     value.b.x == 4 && value.b.y == 5 && value.b.z == 6,
                 {{1, 2, 3}, {4, 5, 6}})
#endif

#endif // TEST_INTEROP_C_STRUCT_INPUTS_RETURN_PADDED_STRUCT_H
