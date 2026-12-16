#include "KeymasterStorageWrapper.h"

namespace umi {
constexpr uint32_t kStorageKey = (7u << 28) | 722u;
constexpr uint32_t kFbeIce = (7u << 28) | 16201u;

Return<void> KeymasterStorageWrapper::generateKey(const hidl_vec<km::KeyParameter>& params,
                                                 generateKey_cb cb) {
    bool storage = false;
    bool ice_present = false;
    for (const auto& param : params) {
        const uint32_t tag = static_cast<uint32_t>(param.tag);
        if (tag == kStorageKey && param.f.boolValue) storage = true;
        if (tag == kFbeIce) ice_present = true;
    }
    // Preserve caller-supplied ICE tags, including their original value.
    if (!storage || ice_present) return backend_->generateKey(params, cb);
    hidl_vec<km::KeyParameter> amended;
    amended.resize(params.size() + 1);
    for (size_t i = 0; i < params.size(); ++i) amended[i] = params[i];
    auto& extra = amended[params.size()];
    extra.tag = static_cast<km::Tag>(kFbeIce);
    extra.f.boolValue = true;
    return backend_->generateKey(amended, cb);
}

Return<void> KeymasterStorageWrapper::getHardwareInfo(getHardwareInfo_cb cb) {
    return backend_->getHardwareInfo(cb);
}
Return<void> KeymasterStorageWrapper::getHmacSharingParameters(getHmacSharingParameters_cb cb) {
    return backend_->getHmacSharingParameters(cb);
}
Return<void> KeymasterStorageWrapper::computeSharedHmac(
    const hidl_vec<km::HmacSharingParameters>& params, computeSharedHmac_cb cb) {
    return backend_->computeSharedHmac(params, cb);
}
Return<void> KeymasterStorageWrapper::verifyAuthorization(uint64_t handle,
    const hidl_vec<km::KeyParameter>& params, const km::HardwareAuthToken& authToken,
    verifyAuthorization_cb cb) {
    return backend_->verifyAuthorization(handle, params, authToken, cb);
}
Return<km::ErrorCode> KeymasterStorageWrapper::addRngEntropy(const hidl_vec<uint8_t>& data) {
    return backend_->addRngEntropy(data);
}
Return<void> KeymasterStorageWrapper::importKey(const hidl_vec<km::KeyParameter>& params,
    km::KeyFormat format, const hidl_vec<uint8_t>& data, importKey_cb cb) {
    return backend_->importKey(params, format, data, cb);
}
Return<void> KeymasterStorageWrapper::importWrappedKey(const hidl_vec<uint8_t>& wrappedKeyData,
    const hidl_vec<uint8_t>& wrappingKeyBlob, const hidl_vec<uint8_t>& maskingKey,
    const hidl_vec<km::KeyParameter>& params, uint64_t passwordSid, uint64_t biometricSid,
    importWrappedKey_cb cb) {
    return backend_->importWrappedKey(wrappedKeyData, wrappingKeyBlob, maskingKey, params,
                                      passwordSid, biometricSid, cb);
}
Return<void> KeymasterStorageWrapper::getKeyCharacteristics(const hidl_vec<uint8_t>& blob,
    const hidl_vec<uint8_t>& clientId, const hidl_vec<uint8_t>& appData,
    getKeyCharacteristics_cb cb) {
    return backend_->getKeyCharacteristics(blob, clientId, appData, cb);
}
Return<void> KeymasterStorageWrapper::exportKey(km::KeyFormat format,
    const hidl_vec<uint8_t>& blob, const hidl_vec<uint8_t>& clientId,
    const hidl_vec<uint8_t>& appData, exportKey_cb cb) {
    return backend_->exportKey(format, blob, clientId, appData, cb);
}
Return<void> KeymasterStorageWrapper::attestKey(const hidl_vec<uint8_t>& blob,
    const hidl_vec<km::KeyParameter>& params, attestKey_cb cb) {
    return backend_->attestKey(blob, params, cb);
}
Return<void> KeymasterStorageWrapper::upgradeKey(const hidl_vec<uint8_t>& blob,
    const hidl_vec<km::KeyParameter>& params, upgradeKey_cb cb) {
    return backend_->upgradeKey(blob, params, cb);
}
Return<km::ErrorCode> KeymasterStorageWrapper::deleteKey(const hidl_vec<uint8_t>& blob) {
    return backend_->deleteKey(blob);
}
Return<km::ErrorCode> KeymasterStorageWrapper::deleteAllKeys() {
    return backend_->deleteAllKeys();
}
Return<km::ErrorCode> KeymasterStorageWrapper::destroyAttestationIds() {
    return backend_->destroyAttestationIds();
}
Return<void> KeymasterStorageWrapper::begin(km::KeyPurpose purpose,
    const hidl_vec<uint8_t>& blob, const hidl_vec<km::KeyParameter>& params,
    const km::HardwareAuthToken& authToken, begin_cb cb) {
    return backend_->begin(purpose, blob, params, authToken, cb);
}
Return<void> KeymasterStorageWrapper::update(uint64_t handle,
    const hidl_vec<km::KeyParameter>& params, const hidl_vec<uint8_t>& input,
    const km::HardwareAuthToken& authToken, const km::VerificationToken& verificationToken,
    update_cb cb) {
    return backend_->update(handle, params, input, authToken, verificationToken, cb);
}
Return<void> KeymasterStorageWrapper::finish(uint64_t handle,
    const hidl_vec<km::KeyParameter>& params, const hidl_vec<uint8_t>& input,
    const hidl_vec<uint8_t>& signature, const km::HardwareAuthToken& authToken,
    const km::VerificationToken& verificationToken, finish_cb cb) {
    return backend_->finish(handle, params, input, signature, authToken, verificationToken, cb);
}
Return<km::ErrorCode> KeymasterStorageWrapper::abort(uint64_t handle) {
    return backend_->abort(handle);
}
}  // namespace umi
