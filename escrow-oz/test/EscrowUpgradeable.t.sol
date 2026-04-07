// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {EscrowFactoryUpgradeable} from "../src/EscrowUpgradeable.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract EscrowUpgradeableTest is Test {
    EscrowFactoryUpgradeable public factory;
    address payable seller = payable(address(0x123));

    function setUp() public {
        EscrowFactoryUpgradeable implementation = new EscrowFactoryUpgradeable();
        bytes memory initData = abi.encodeWithSelector(EscrowFactoryUpgradeable.initialize.selector);
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
        factory = EscrowFactoryUpgradeable(address(proxy));
    }

    function test_CreateOrder() public {
        factory.createOrder(seller);
        
        // Check that a new escrow contract was pushed to the array
        assertEq(factory.getAllOrders().length, 1);
    }
}