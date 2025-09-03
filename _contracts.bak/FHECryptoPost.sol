// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.24;

import {
    FHE, 
    euint8, 
    euint32, 
    euint64, 
    euint256, 
    eaddress, 
    ebytes32, 
    ebool, 
    externalEuint32
} from "@fhevm/solidity/lib/FHE.sol";
import {SepoliaConfig} from "@fhevm/solidity/config/ZamaConfig.sol";


contract FHECryptoPost is SepoliaConfig {
    // Message structure for on-chain storage
    struct EncryptedMessage {
        eaddress sender;
        eaddress recipient;
        euint64 timestamp;
        euint8 messageType;     // 0: on-chain, 1: IPFS
        euint8 priority;        // 1-5 priority levels
        euint64 deliveryTime;   // When mesage can be decrypted
        ebytes32[] encryptedChunks;     // For short message
        ebytes32 ipfsHashEncrypted;     // For long messages on IPFS
        euint32 smapScore;
        ebool isDelivered;
        ebool isConditional;    // Requires conditions to be met
    }

    // Conditional delivery rules
    struct DeliveryCondition {
        euint8 conditionType;   // 0: time, 1: event, 2: multi-sig
        euint64 targetValue;    // Threshold or target
        euint8 requiredSignatures;  // For multi-sig conditions
        ebool isMet;
    }

    mapping(euint64 => EncryptedMessage) public messages;
    mapping(euint64 => DeliveryCondition) public conditions;
    mapping(eaddress => euint64[]) public userInbox;
    mapping(eaddress => euint64[]) public userSent;

    euint64 private messageNextId;

}

