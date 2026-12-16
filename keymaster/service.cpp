#include "KeymasterStorageWrapper.h"
#include <dlfcn.h>
#include <hidl/HidlTransportSupport.h>
#include <cstdio>
#include <cstring>
#include <unistd.h>
#include <utils/Errors.h>

int main(int argc, char** argv) {
    // CLO-UMI-476: wait for the HAL before the synchronous late /data mount.
    // AOSP documents that otherwise init/vold can deadlock during metadata encryption.
    if (argc == 2 && std::strcmp(argv[1], "--wait-for-hal") == 0) {
        for (int attempt = 0; attempt < 150; ++attempt) {
            auto hal = umi::km::IKeymasterDevice::tryGetService("default");
            if (hal != nullptr) {
                bool replied = false;
                auto result = hal->getHardwareInfo([&](auto&&...) { replied = true; });
                if (result.isOk() && replied) {
                    std::fprintf(stderr, "RESULTADO=KEYMASTER_LISTO;RC=0\n");
                    return 0;
                }
            }
            usleep(100000);
        }
        std::fprintf(stderr, "RESULTADO=KEYMASTER_TIMEOUT;RC=9\n");
        return 9;
    }
    // Acknowledgement guard for the first manually managed recovery validation.
    if (argc != 2 || std::strcmp(argv[1], "--serve-tee") != 0) {
        std::fprintf(stderr, "RESULTADO=NO_HAL_SIN_FLAG\nRC=2\n");
        return 2;
    }
    // Prevent an accidental second registration over the stock default service.
    if (umi::km::IKeymasterDevice::tryGetService("default") != nullptr) {
        std::fprintf(stderr, "RESULTADO=HAL_DEFAULT_YA_ACTIVO\nRC=3\n");
        return 3;
    }
    void* library = dlopen("libqtikeymaster4.so", RTLD_NOW | RTLD_LOCAL);
    if (library == nullptr) {
        std::fprintf(stderr, "RESULTADO=FALLO_DLOPEN_QTI: %s\nRC=4\n", dlerror());
        return 4;
    }
    // Verified public QTI ELF returns the allocated raw interface pointer in x0.
    using Factory = umi::km::IKeymasterDevice* (*)();
    auto factory = reinterpret_cast<Factory>(
        dlsym(library, "_ZN9keymaster4V4_021CreateKeymasterDeviceEv"));
    if (factory == nullptr) {
        std::fprintf(stderr, "RESULTADO=FACTORY_QTI_NO_DISPONIBLE: %s\nRC=5\n", dlerror());
        return 5;
    }
    ::android::sp<umi::km::IKeymasterDevice> backend(factory());
    if (backend == nullptr) {
        std::fprintf(stderr, "RESULTADO=FACTORY_QTI_NULL\nRC=6\n");
        return 6;
    }
    ::android::hardware::configureRpcThreadpool(1, true);
    ::android::sp<umi::KeymasterStorageWrapper> wrapper(new umi::KeymasterStorageWrapper(backend));
    if (wrapper->registerAsService("default") != ::android::OK) {
        std::fprintf(stderr, "RESULTADO=FALLO_REGISTRO_DEFAULT\nRC=7\n");
        return 7;
    }
    std::fprintf(stderr, "RESULTADO=HAL_WRAPPER_LISTO\nRC=0\n");
    ::android::hardware::joinRpcThreadpool();
    // Do not dlclose: the backend's vtable and callbacks belong to this library.
    std::fprintf(stderr, "RESULTADO=RPC_TERMINADO\nRC=8\n");
    return 8;
}
