// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract OnChainMessenger {

    struct Message {
        uint id;
        address sender;
        address recipient;
        uint256 timestamp;
        string content;
    }

    // Event ที่จะถูกปล่อยออกมาเมื่อมีข้อความใหม่ถูกส่ง
    // DApp หรือแอปพลิเคชันภายนอกสามารถดักฟัง Event นี้ได้
    event MessageSent(
        uint indexed id,
        address indexed from,
        address indexed to,
        uint256 timestamp,
        string content  
    );

    // Array กลางสำหรับเก็บข้อความทั้งหมด
    Message[] public messages;

    // Mapping เพื่อช่วยให้ค้นหาข้อความที่ "ส่ง" ได้อย่างรวดเร็ว
    // mapping(address => array of message IDs)
    mapping(address => uint[]) public sentMessageIds;

    // Mapping เพื่อช่วยให้ค้นหาข้อความที่ "ได้รับ" ได้อย่างรวดเร็ว
    mapping(address => uint[]) public receivedMessageIds;

    function sendMessage(address _recipient, string memory _content) public {
        // ตรวจสอบเงื่อนไขเบื้องต้น
        require(_recipient != address(0), "Recipient address cannot be the zero address.");
        require(bytes(_content).length > 0, "Message content cannot be empty");

        // กำหนด ID ของข้อความใหม่
        uint messageId = messages.length;

        // สร้างและเก็บข้อความใหม่ลงใน Array กลาง
        messages.push(Message({
            id: messageId,
            sender: msg.sender,
            recipient: _recipient,
            content: _content,
            timestamp: block.timestamp
        }));

        // บันทึก ID ของข้อความนี้ไปยังรายการของผู้ส่งและผู้รับ
        sentMessageIds[msg.sender].push(messageId);
        receivedMessageIds[_recipient].push(messageId);

        // ปล่อย event เพื่อแจ้งให้แอปพลิเคชั่นภายนอกทราบ
        emit MessageSent(
            messageId,
            msg.sender,
            _recipient,
            block.timestamp,
            _content
        );
    }


    function getReceivedMessages(address _userAddress) public view returns (Message[] memory) {
        uint[] memory _ids = receivedMessageIds[_userAddress];
        Message[] memory _messages = new Message[](_ids.length);

        for (uint i = 0; i < _ids.length; i++) {
            _messages[i] = _messages[_ids[i]];
        }

        return _messages;
    }


    function getSentMessages(address _userAddress) public view returns (Message[] memory) {
        uint[] memory _ids = sentMessageIds[_userAddress];
        Message[] memory _messages = new Message[](_ids.length);

        for (uint i = 0; i < _ids.length; i++) {
            _messages[i] = messages[_ids[i]];
        }

        return _messages;
    }
}