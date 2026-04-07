// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

contract CrowdfundingUpgradeable is Initializable {
    
    // --- STATE VARIABLES ---
    address public owner;
    uint256 public goal;
    uint256 public deadline;
    uint256 public totalRaised;
    mapping(address => uint256) public contributions;

    // --- EVENTS ---
    event Contribution(address indexed contributor, uint256 amount);
    event GoalReached(uint256 totalRaised);
    event RefundClaimed(address indexed contributor, uint256 amount);
    event OwnerWithdrawal(uint256 amount);

    modifier onlyAfterDeadline() {
        require(block.timestamp >= deadline, "Deadline has not passed yet");
        _;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    // --- INITIALIZATION (Replaces Constructor) ---
    function initialize(uint256 _goal, uint256 _durationInSeconds) public initializer {
        owner = msg.sender;
        goal = _goal;
        deadline = block.timestamp + _durationInSeconds;
    }

    // --- 1. CONTRIBUTE ---
    function contribute() external payable {
        require(block.timestamp < deadline, "Campaign has ended");
        require(msg.value > 0, "Must send ETH");

        contributions[msg.sender] += msg.value;
        totalRaised += msg.value;

        emit Contribution(msg.sender, msg.value);
    }

    // --- 2. OWNER WITHDRAW ---
    function withdraw() external onlyOwner {
        require(totalRaised >= goal, "Funding goal was not met");
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");

        (bool success, ) = owner.call{value: balance}("");
        require(success, "Transfer failed");

        emit OwnerWithdrawal(balance);
    }

    // --- 3. USER REFUND ---
    function refund() external onlyAfterDeadline {
        require(totalRaised < goal, "Goal was met, cannot refund");
        uint256 amount = contributions[msg.sender];
        require(amount > 0, "No contributions to refund");

        contributions[msg.sender] = 0; 
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed");

        emit RefundClaimed(msg.sender, amount);
    }

    function timeLeft() external view returns (uint256) {
        if (block.timestamp >= deadline) return 0;
        return deadline - block.timestamp;
    }
}