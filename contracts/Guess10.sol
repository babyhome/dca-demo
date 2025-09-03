// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { FHE, ebool, euint8, euint256, externalEuint8, fromExternal } from "@fhevm/solidity/lib/FHE.sol";
import {SepoliaConfig} from "@fhevm/solidity/config/ZamaConfig.sol";

contract Guess10 is SepoliaConfig {
    enum Phase { 
        Open, 
        Closed, 
        Revealed
    }

    struct RoundInfo {
        Phase phase;
        uint64 deadline;
    }

    // ==== Admin ========
    address public owner;
    uint256 public submissionFee;
    uint64 public cooldown;
    mapping(address => uint64) public lastSubmitAt;     // time (unix) send
    mapping(address => bool) public banned;

    modifier onlyOwner() {
        require(msg.sender == owner, "only owner");
        _;
    }

    // ==== Game State ======== 
    uint256 public currentRound;
    mapping(uint256 => euint8[10]) private _secrets;
    mapping(uint256 => mapping(address => euint8)) private _encScore;
    mapping(uint256 => mapping(address => uint8)) public score;

    mapping(uint256 => address[]) public players;

    mapping(uint256 => mapping(address => bool)) public played;

    mapping(uint256 => RoundInfo) public rounds;

    event RoundOpened(uint256 indexed roundId, uint64 deadline);
    event GuessSubmitted(uint256 indexed roundId, address indexed player);
    event RoundClosed(uint256 indexed roundId);
    event ScoreRevealRequested(uint256 indexed roundId, address indexed player, uint256 requestId);
    event ScoreRevealed(uint256 indexed roundId, address indexed player, uint8 score);
    event SubmissionFeeSet(uint256 feeWei);
    event CooldownSet(uint64 seconds_);
    event BanSet(address indexed who, bool banned);

    constructor() {
        owner = msg.sender;
        cooldown = 30;  // 30 seconds to start
        submissionFee = 0;  // fee to start 0
    }

    // ==== Admin funcs
    function setSubmissionFee(uint256 newFee) external onlyOwner {
        submissionFee = newFee;
        emit SubmissionFeeSet(newFee);
    }

    function setCooldown(uint64 sec) external onlyOwner {
        cooldown = sec;
        emit CooldownSet(sec);
    }

    function ban(address who, bool v) external onlyOwner {
        banned[who] = v;
        emit BanSet(who, v);
    }

    function withdraw(address payable to) external onlyOwner {
        to.transfer(address(this).balance);
    }

    /// @dev เปิดรอบใหม่ และสุ่มเลขลับ 10 ตัวแบบเข้ารหัสบนเชน (0-99)

}

