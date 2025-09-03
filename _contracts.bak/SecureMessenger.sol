// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import "hardhat/console.sol";

contract SecureMessenger is EIP712 {
    using ECDSA for bytes32;

    struct Message {
        address sender;
        address recipient;
        uint256 timestamp;
        string content;
        bool isEncrypted;
        bool isFile;
        uint256 replyToId;
    }

    mapping(address => bytes) public publicKeys;

    // Mapping สำหรับเก็บข้อความ
    mapping(address => mapping(address => uint256[])) private _userMessages;
    mapping(uint256 => Message) private _messages;
    uint256 private _messageCount;

    event MessageSent(
        address indexed sender,
        address indexed recipient,
        uint256 indexed messageId,
        uint256 timestamp,
        string content,
        bool isEncrypted,
        bool isFile,
        uint256 replyToId
    );

    event PublicKeyRegistered(address indexed user, bytes publicKey);

    constructor() EIP712("SecureMessenger", "1.0") {}

    function registerPublicKey(bytes calldata publicKey) external {
        console.log("length: ", publicKey.length);
        require(publicKey.length == 42, "Invalid public key length");
        publicKeys[msg.sender] = publicKey;
        emit PublicKeyRegistered(msg.sender, publicKey);
    }

    function sendMessage(
        address recipient,
        string calldata content,
        bool isEncrypted,
        bool isFile,
        uint256 replyToId
    ) external {
        require(recipient != address(0), "Invalid recipient");
        require(bytes(content).length > 0, "Empty content");

        // ตรวจสอบการตอบกลับ
        if (replyToId != 0) {
            require(replyToId < _messageCount, "Invalid reply ID");
            Message storage parent = _messages[replyToId];
            require(
                parent.sender == msg.sender ||
                    parent.recipient == msg.sender ||
                    parent.sender == recipient ||
                    parent.recipient == recipient,
                "Reply not allowed"
            );
        }

        // ตรวจสอบขนาดข้อความ
        bool useIPFS = bytes(content).length > 256;
        string memory finalContent = useIPFS ? _storeInIPFS(content) : content;

        // สร้างข้อความใหม่
        uint256 newId = _messageCount++;
        _messages[newId] = Message({
            sender: msg.sender,
            recipient: recipient,
            timestamp: block.timestamp,
            content: finalContent,
            isEncrypted: isEncrypted,
            isFile: useIPFS || isFile,
            replyToId: replyToId
        });

        // บันทึกการอ้างอิง
        _userMessages[msg.sender][recipient].push(newId);
        _userMessages[recipient][msg.sender].push(newId);

        emit MessageSent(
            msg.sender,
            recipient,
            newId,
            block.timestamp,
            finalContent,
            isEncrypted,
            useIPFS || isFile,
            replyToId
        );
    }

    // ฟังก์ชันสำหรับอ่านข้อความ
    function getMessage(
        uint256 messageId
    )
        external
        view
        returns (
            address sender,
            address recipient,
            uint256 timestamp,
            string memory content,
            bool isEncrypted,
            bool isFile,
            uint256 replyToId
        )
    {
        require(messageId < _messageCount, "Invalid message ID");
        Message storage message = _messages[messageId];
        require(msg.sender == message.sender || msg.sender == message.recipient, "Not authorized");

        return (
            message.sender,
            message.recipient,
            message.timestamp,
            message.content,
            message.isEncrypted,
            message.isFile,
            message.replyToId
        );
    }

    // ฟังก์ชันสำหรับดึงการสนทนา
    function getConversation(
        address partner,
        uint256 limit,
        uint256 offset
    ) external view returns (uint256[] memory messageIds) {
        uint256 count = _userMessages[msg.sender][partner].length;
        if (offset >= count) return new uint256[](0);

        uint256 resultSize = (count - offset) > limit ? limit : count - offset;

        messageIds = new uint256[](resultSize);
        for (uint256 i = 0; i < resultSize; i++) {
            messageIds[i] = _userMessages[msg.sender][partner][offset + i];
        }
    }

    // ฟังก์ชันจำลองการเก็บข้อมูลใน IPFS
    function _storeInIPFS(string memory content) private pure returns (string memory) {
        // ในสภาพแวดล้อมจริง ควรเชื่อมต่อกับ IPFS API
        // ตัวอย่าง: ส่งไปยัง IPFS และได้ CID กลับมา
        bytes memory contentBytes = bytes(content);
        bytes32 hashes = keccak256(contentBytes);

        // สร้าง CID แบบง่าย (ควรใช้ Multihash ในสภาพแวดล้อมจริง)
        return string(abi.encodePacked("ipfs://", _toBase58(hashes)));
    }

    // ฟังก์ชันช่วยสำหรับการเข้ารหัส Base58 (ลดขนาด)
    function _toBase58(bytes32 hashed) private pure returns (bytes memory) {
        bytes memory aplhabet = "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz";
        uint8[] memory digits = new uint8[](46);
        uint256 num = uint256(hashed);

        for (uint256 i = 0; num > 0; i++) {
            digits[digits.length - 1 - i] = uint8(num % 58);
            num /= 58;
        }

        bytes memory output = new bytes(digits.length);
        for (uint256 i = 0; i < digits.length; i++) {
            output[i] = aplhabet[digits[i]];
        }

        return output;
    }
}
