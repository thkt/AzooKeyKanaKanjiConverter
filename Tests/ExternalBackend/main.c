#include "AZKNeuralBackend.h"
#include <assert.h>

static azk_model *load(const char *path, bool cpu) { return NULL; }
static void release(azk_model *model) {}
static int32_t token(const azk_model *model) { return 0; }
static int32_t encode(const azk_model *m, const char *s, int32_t n, int32_t *o, int32_t cap, bool bos) { return 0; }
static int32_t piece(const azk_model *m, int32_t t, char *o, int32_t cap) { return 0; }
static azk_context *create(azk_model *m, int32_t n, bool r, bool cpu) { return NULL; }
static void destroy(azk_context *ctx) {}
static int32_t decode(azk_context *ctx, const int32_t *t, int32_t n, int32_t p, int32_t s, int32_t start) { return -1; }
static float *logits(azk_context *ctx) { return NULL; }
static bool trim(azk_context *ctx, int32_t s, int32_t start, int32_t end) { return false; }
static void copy(azk_context *ctx, int32_t a, int32_t b, int32_t start, int32_t end) {}
static int32_t position(azk_context *ctx, int32_t s) { return -1; }

int main(void) {
    static const azk_neural_api_v1 incomplete = {.size = sizeof(azk_neural_api_v1)};
    assert(!azk_linked_neural_backend_v1());
    assert(!azk_register_neural_backend_v1(NULL));
    assert(!azk_register_neural_backend_v1(&incomplete));
    assert(!azk_linked_neural_backend_v1());
    static const azk_neural_api_v1 api = {
        sizeof(api), NULL, load, release, token, token, token, encode, piece,
        create, destroy, decode, logits, trim, copy, position, NULL, NULL, NULL
    };
    azk_neural_api_v1 other = api;
    other.size--;
    assert(!azk_register_neural_backend_v1(&other));
    assert(azk_register_neural_backend_v1(&api));
    assert(azk_linked_neural_backend_v1() == &api);
    assert(azk_register_neural_backend_v1(&api));
    other = api;
    assert(!azk_register_neural_backend_v1(&other));
    assert(azk_linked_neural_backend_v1() == &api);
}
