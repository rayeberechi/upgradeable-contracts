// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {AuctionUpgradeable} from "../src/AuctionUpgradeable.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract AuctionUpgradeableTest is Test {
    AuctionUpgradeable public auction;

    function setUp() public {
        AuctionUpgradeable implementation = new AuctionUpgradeable();
        
        // Initialize with 1 day bidding time and 1 ether starting price
        bytes memory initData = abi.encodeWithSelector(AuctionUpgradeable.initialize.selector, 1 days, 1 ether);
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
        auction = AuctionUpgradeable(address(proxy));
    }

    function test_InitializeSetsState() public view {
        assertEq(auction.owner(), address(this));
        assertEq(auction.highestBid(), 1 ether);
    }

    function test_Bid() public {
        // Bid 2 ETH to beat the 1 ETH starting price
        auction.bid{value: 2 ether}();
        
        assertEq(auction.highestBidder(), address(this));
        assertEq(auction.highestBid(), 2 ether);
    }
}