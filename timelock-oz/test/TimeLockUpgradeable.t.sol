// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {TimeLockUpgradeable} from "../src/TimeLockUpgradeable.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract TimeLockUpgradeableTest is Test {
    TimeLockUpgradeable public timeLock;

    function setUp() public {
        TimeLockUpgradeable implementation = new TimeLockUpgradeable();
        bytes memory initData = abi.encodeWithSelector(TimeLockUpgradeable.initialize.selector);
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
        timeLock = TimeLockUpgradeable(address(proxy));
    }

    function test_Deposit() public {
        uint unlockTime = block.timestamp + 1 days;
        
        // Send 1 ETH along with the deposit function
        timeLock.deposit{value: 1 ether}(unlockTime);
        
        assertEq(timeLock.getVaultCount(address(this)), 1);
        assertEq(timeLock.getTotalBalance(address(this)), 1 ether);
    }
}