// Diagnostic only: creates two disposable keys; never reads existing key files.
// HIDL signatures: hardware/interfaces/keymaster/4.0/{types,IKeymasterDevice}.hal.
#include <android/hardware/keymaster/4.0/IKeymasterDevice.h>
#include <cstdio>
#include <cstring>

using android::sp;
using android::hardware::hidl_vec;
namespace km = android::hardware::keymaster::V4_0;
constexpr int kNotRun = 100001;
constexpr int kTransport = 100002;
constexpr uint32_t kStorageKey = (7u << 28) | 722u;
constexpr uint32_t kFbeIce = (7u << 28) | 16201u;

struct DisposableKey {
    sp<km::IKeymasterDevice> device;
    hidl_vec<uint8_t> blob;
    bool pending = false;
    int erase() {
        if (!pending) return kNotRun;
        auto result = device->deleteKey(blob);
        if (!result.isOk()) return kTransport;
        const int code = static_cast<int>(static_cast<km::ErrorCode>(result));
        if (code == 0) { pending = false; blob.resize(0); }
        return code;
    }
    ~DisposableKey() { if (pending) (void)erase(); }
};

struct Result { int generate = kNotRun, export_key = kNotRun, cleanup = kNotRun; };

static Result probe(const sp<km::IKeymasterDevice>& device, bool ice) {
    Result result;
    DisposableKey key{device, {}, false};
    hidl_vec<km::KeyParameter> params;
    params.resize(ice ? 6 : 5);
    params[0].tag = km::Tag::ALGORITHM;
    params[0].f.algorithm = km::Algorithm::AES;
    params[1].tag = km::Tag::KEY_SIZE;
    params[1].f.integer = 256;
    params[2].tag = km::Tag::PURPOSE;
    params[2].f.purpose = km::KeyPurpose::ENCRYPT;
    params[3].tag = km::Tag::PURPOSE;
    params[3].f.purpose = km::KeyPurpose::DECRYPT;
    params[4].tag = static_cast<km::Tag>(kStorageKey);
    params[4].f.boolValue = true;
    if (ice) {
        params[5].tag = static_cast<km::Tag>(kFbeIce);
        params[5].f.boolValue = true;
    }
    auto generated = device->generateKey(params,
        [&](km::ErrorCode error, const hidl_vec<uint8_t>& blob,
            const km::KeyCharacteristics&) {
            result.generate = static_cast<int>(error);
            // Retain only blobs returned by THIS generateKey call, for cleanup.
            if (blob.size() != 0) { key.blob = blob; key.pending = true; }
        });
    if (!generated.isOk()) result.generate = kTransport;
    if (result.generate == 0 && key.pending) {
        const hidl_vec<uint8_t> empty;
        auto exported = device->exportKey(km::KeyFormat::RAW, key.blob, empty, empty,
            [&](km::ErrorCode error, const hidl_vec<uint8_t>&) {
                result.export_key = static_cast<int>(error);
                // Deliberately discard all exported material without printing/writing it.
            });
        if (!exported.isOk()) result.export_key = kTransport;
    }
    if (key.pending) result.cleanup = key.erase();
    return result;
}

int main(int argc, char** argv) {
    Result a, b;
    const bool acknowledged = argc == 2 && std::strcmp(argv[1], "--allow-tee-test") == 0;
    auto device = acknowledged ? km::IKeymasterDevice::tryGetService("default") : nullptr;
    if (device != nullptr) {
        a = probe(device, false);
        if (a.cleanup == 0 || a.cleanup == kNotRun) b = probe(device, true);
    }
    const bool cleanup_ok = (a.cleanup == 0 || a.cleanup == kNotRun) &&
                            (b.cleanup == 0 || b.cleanup == kNotRun);
    const int rc = device != nullptr && cleanup_ok &&
                   a.generate != kTransport && b.generate != kTransport &&
                   a.generate != kNotRun && b.generate != kNotRun &&
                   a.export_key != kTransport && b.export_key != kTransport ? 0 : 1;
    std::printf("GENA=%d\nEXPORTA=%d\nDELA=%d\nGENB=%d\nEXPORTB=%d\nDELB=%d\nRESULTADO=%s\nRC=%d\n",
        a.generate, a.export_key, a.cleanup, b.generate, b.export_key, b.cleanup,
        !acknowledged ? "NO_AUTORIZADO_SIN_FLAG" : device == nullptr ? "HAL_NO_DISPONIBLE" :
        cleanup_ok ? "PRUEBA_COMPLETADA_COMPARAR_CODIGOS" : "FALLO_ELIMINACION_CLAVE_PRUEBA", rc);
    return rc;
}
