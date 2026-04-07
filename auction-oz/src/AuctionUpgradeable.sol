// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

// 1. Import the Initializable contract from OpenZeppelin
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

// 2. Inherit Initializable
contract AuctionUpgradeable is Initializable {
    
    // --- STATE VARIABLES ---
    address payable public owner;
    uint256 public auctionEndTime;
    uint256 public highestBid;
    address public highestBidder;
    mapping(address => uint256) public pendingReturns;
    bool public ended;

    // --- EVENTS & ERRORS ---
    event HighestBidIncreased(address indexed bidder, uint256 amount);
    event AuctionEnded(address winner, uint256 amount);

    error AuctionAlreadyEnded();
    error BidNotHighEnough(uint256 currentHighest);
    error AuctionNotYetEnded();
    error AuctionEndAlreadyCalled();

    // 3. Replace constructor with initialize function
    // The 'initializer' modifier ensures this can only be run ONCE
    function initialize(uint256 _biddingTime, uint256 _startingPrice) public initializer {
        owner = payable(msg.sender);
        auctionEndTime = block.timestamp + _biddingTime;
        highestBid = _startingPrice;
    }

    // --- BIDDING ---
    function bid() external payable {
        if (block.timestamp > auctionEndTime) revert AuctionAlreadyEnded();
        if (msg.value <= highestBid) revert BidNotHighEnough(highestBid);

        if (highestBidder != address(0)) {
            pendingReturns[highestBidder] += highestBid;
        }

        highestBidder = msg.sender;
        highestBid = msg.value;
        
        emit HighestBidIncreased(msg.sender, msg.value);
    }

    // --- WITHDRAW REFUNDS ---
    function withdraw() external returns (bool) {
        uint256 amount = pendingReturns[msg.sender];
        if (amount > 0) {
            pendingReturns[msg.sender] = 0;
            if (!payable(msg.sender).send(amount)) {
                pendingReturns[msg.sender] = amount;
                return false;
            }
        }
        return true;
    }

    // --- END AUCTION ---
    function auctionEnd() external {
        if (msg.sender != owner) revert("Only owner can end");
        if (block.timestamp < auctionEndTime) revert AuctionNotYetEnded();
        if (ended) revert AuctionEndAlreadyCalled();

        ended = true;
        emit AuctionEnded(highestBidder, highestBid);
       
        if (highestBidder != address(0)) {
             (bool success, ) = owner.call{value: highestBid}("");
             require(success, "Transfer to owner failed");
        }
    }
}