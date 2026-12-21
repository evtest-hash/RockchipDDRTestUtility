#include "CDDRBlob.h"

const unsigned char *ddr_cfgs_blob_ptr(void) {
    return ddr_cfgs_blob_start;
}

size_t ddr_cfgs_blob_len(void) {
    return (size_t)(ddr_cfgs_blob_end - ddr_cfgs_blob_start);
}

#if defined(__linux__)
#include <lzma.h>

// Apple Compression's COMPRESSION_LZMA stream uses the XZ container.
size_t ddr_cfgs_decode(unsigned char *output, size_t capacity) {
    size_t in = 8, out = 0;
    uint64_t limit = 128ULL << 20;
    size_t length = ddr_cfgs_blob_len();
    if (length <= in) return 0;
    lzma_ret status = lzma_stream_buffer_decode(&limit, 0, NULL,
        ddr_cfgs_blob_ptr(), &in, length, output, &out, capacity);
    return status == LZMA_OK && in == length ? out : 0;
}
#endif
