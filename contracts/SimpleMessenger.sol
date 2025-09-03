// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract SimpleMessenger {
    struct Message {
        uint256 id;
        address sender;
        address recipient;
        string content;
        uint256 timestamp;
        bool isRead;
    }

    struct User {
        string username;
        string publicKey;
        bool isRegistered;
        uint256 messageCount;
    }

    // State variables
    mapping(address => User) public users;
    mapping(uint256 => Message) public messages;
    mapping(address => uint256[]) public userMessages;  // ข้อความที่ user ได้รับ
    mapping(address => uint256[]) public sentMessages;  // ข้อความที่ user ส่งออก

    uint256 public messageCounter;
    uint256 public userCount;

    address[] public registeredUsers;

    // Events
    event UserRegistered(address indexed user, string username);
    event MessageSent(
        uint256 indexed messageId,
        address indexed sender,
        address indexed recipient,
        uint256 timestamp
    );
    event MessageRead(uint256 indexed messageId, address indexed reader);

    // Modifires
    modifier onlyRegistered {
        require(users[msg.sender].isRegistered, "User not registered");
        _;
    }

    modifier messageExists(uint256 _messageId) {
        require(_messageId < messageCounter, "Message does not exist");
        _;
    }


    function registerUser(string memory _username, string memory _publicKey) external {
        require(!users[msg.sender].isRegistered, "User already registered");
        require(bytes(_username).length > 0, "Username cannot be empty");

        users[msg.sender] = User({
            username: _username,
            publicKey: _publicKey,
            isRegistered: true,
            messageCount: 0
        });

        registeredUsers.push(msg.sender);
        userCount++;

        emit UserRegistered(msg.sender, _username);
    }

    function sendMessage(address _recipient, string memory _content) external onlyRegistered returns (uint256) {
        require(users[_recipient].isRegistered, "Recipient not registered");
        require(bytes(_content).length > 0, "Message cannot be empty");
        require(_recipient != msg.sender, "Cannot send message to yourself");

        uint256 messageId = messageCounter;

        messages[messageId] = Message({
            id: messageId,
            sender: msg.sender,
            recipient: _recipient,
            content: _content,
            timestamp: block.timestamp,
            isRead: false
        });

        userMessages[_recipient].push(messageId);
        userMessages[msg.sender].push(messageId);

        users[msg.sender].messageCount++;
        messageCounter++;

        emit MessageSent(messageId, msg.sender, _recipient, block.timestamp);

        return messageId;
    }


    function markAsRead(uint256 _messageId) external messageExists(_messageId) {
        Message storage _message = messages[_messageId];
        require(_message.recipient == msg.sender, "Only recipient can mark message as read");

        _message.isRead = true;
        emit MessageRead(_messageId, msg.sender);
    }

    function getMessage(uint256 _messageId) external view messageExists(_messageId) returns (Message memory) {
        Message memory _message = messages[_messageId];
        require(_message.sender == msg.sender || _message.recipient == msg.sender, "Not authorized to view this message");

        return _message;
    }


    function getReceivedMessages() external view onlyRegistered returns (uint256[] memory) {
        return userMessages[msg.sender];
    }


    function getSentMessages() external view onlyRegistered returns (uint256[] memory) {
        return sentMessages[msg.sender];
    }


    function getUser(address _userAddress) external view returns (User memory) {
        require(users[_userAddress].isRegistered, "User not found");
        return users[_userAddress];
    }


    function getAllUsers() external view returns (address[] memory) {
        return registeredUsers;
    }


    function getUnreadMessageCount() external view onlyRegistered returns (uint256) {
        uint256[] memory _receivedMessages = userMessages[msg.sender];
        uint256 unreadCount = 0;

        for (uint256 i = 0; i < _receivedMessages.length; i++) {
            if (!messages[_receivedMessages[i]].isRead) {
                unreadCount++;
            }
        }

        return unreadCount;
    }


    function updatePublicKey(string memory _newPublicKey) external onlyRegistered {
        users[msg.sender].publicKey = _newPublicKey;
    }


    // Get latest messages (pagination support)
    function getLatestMessages(uint256 _count) external view onlyRegistered returns(uint256[] memory) {
        uint256[] memory _receivedMessages = userMessages[msg.sender];
        uint256 _totalMessages = _receivedMessages.length;

        if (_totalMessages == 0) {
            return new uint256[](0);
        }

        uint256 count = _count > _totalMessages ? _totalMessages : _count;
        uint256[] memory latestMessages = new uint256[](count);

        for (uint256 i = 0; i < count; i++) {
            latestMessages[i] = _receivedMessages[_totalMessages - 1 - i];
        }

        return latestMessages;
    }
}
