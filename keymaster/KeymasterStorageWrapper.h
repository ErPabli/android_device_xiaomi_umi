#pragma once

#include <android/hardware/keymaster/4.0/IKeymasterDevice.h>

namespace umi {
namespace km = ::android::hardware::keymaster::V4_0;
using ::android::hardware::hidl_vec;
using ::android::hardware::Return;

// QTI's local factory creates the backend in this process. No second HAL service.
class KeymasterStorageWrapper final : public km::IKeymasterDevice {
  public:
    explicit KeymasterStorageWrapper(const ::android::sp<km::IKeymasterDevice>& backend)
        : backend_(backend) {}

    Return<void> getHardwareInfo(getHardwareInfo_cb cb) override;
    Return<void> getHmacSharingParameters(getHmacSharingParameters_cb cb) override;
    Return<void> computeSharedHmac(const hidl_vec<km::HmacSharingParameters>& params,
                                   computeSharedHmac_cb cb) override;
    Return<void> verifyAuthorization(uint64_t operationHandle,
        const hidl_vec<km::KeyParameter>& parametersToVerify,
        const km::HardwareAuthToken& authToken, verifyAuthorization_cb cb) override;
    Return<km::ErrorCode> addRngEntropy(const hidl_vec<uint8_t>& data) override;
    Return<void> generateKey(const hidl_vec<km::KeyParameter>& params, generateKey_cb cb) override;
    Return<void> importKey(const hidl_vec<km::KeyParameter>& params, km::KeyFormat format,
        const hidl_vec<uint8_t>& data, importKey_cb cb) override;
    Return<void> importWrappedKey(const hidl_vec<uint8_t>& wrappedKeyData,
        const hidl_vec<uint8_t>& wrappingKeyBlob, const hidl_vec<uint8_t>& maskingKey,
        const hidl_vec<km::KeyParameter>& unwrappingParams, uint64_t passwordSid,
        uint64_t biometricSid, importWrappedKey_cb cb) override;
    Return<void> getKeyCharacteristics(const hidl_vec<uint8_t>& blob,
        const hidl_vec<uint8_t>& clientId, const hidl_vec<uint8_t>& appData,
        getKeyCharacteristics_cb cb) override;
    Return<void> exportKey(km::KeyFormat format, const hidl_vec<uint8_t>& blob,
        const hidl_vec<uint8_t>& clientId, const hidl_vec<uint8_t>& appData,
        exportKey_cb cb) override;
    Return<void> attestKey(const hidl_vec<uint8_t>& blob,
        const hidl_vec<km::KeyParameter>& params, attestKey_cb cb) override;
    Return<void> upgradeKey(const hidl_vec<uint8_t>& blob,
        const hidl_vec<km::KeyParameter>& params, upgradeKey_cb cb) override;
    Return<km::ErrorCode> deleteKey(const hidl_vec<uint8_t>& blob) override;
    Return<km::ErrorCode> deleteAllKeys() override;
    Return<km::ErrorCode> destroyAttestationIds() override;
    Return<void> begin(km::KeyPurpose purpose, const hidl_vec<uint8_t>& blob,
        const hidl_vec<km::KeyParameter>& params, const km::HardwareAuthToken& authToken,
        begin_cb cb) override;
    Return<void> update(uint64_t operationHandle, const hidl_vec<km::KeyParameter>& params,
        const hidl_vec<uint8_t>& input, const km::HardwareAuthToken& authToken,
        const km::VerificationToken& verificationToken, update_cb cb) override;
    Return<void> finish(uint64_t operationHandle, const hidl_vec<km::KeyParameter>& params,
        const hidl_vec<uint8_t>& input, const hidl_vec<uint8_t>& signature,
        const km::HardwareAuthToken& authToken, const km::VerificationToken& verificationToken,
        finish_cb cb) override;
    Return<km::ErrorCode> abort(uint64_t operationHandle) override;

  private:
    ::android::sp<km::IKeymasterDevice> backend_;
};
}  // namespace umi
