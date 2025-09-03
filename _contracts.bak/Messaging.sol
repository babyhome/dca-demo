// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract Messaging {
    mapping(address => string[]) public messages;

    event MessageSent(address indexed from, address indexed to, string message);

    function sendMessage(address to, string memory message) public {
        messages[to].push(message);
        emit MessageSent(msg.sender, to, message);
    }

    function getMessage(address user) public view returns (string[] memory) {
        return messages[user];
    }
}
