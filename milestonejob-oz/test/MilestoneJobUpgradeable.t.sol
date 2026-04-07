// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {MilestoneJobFactoryUpgradeable} from "../src/MilestoneJobUpgradeable.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract MilestoneJobUpgradeableTest is Test {
    MilestoneJobFactoryUpgradeable public factory;
    address payable freelancer = payable(address(0x456));

    function setUp() public {
        MilestoneJobFactoryUpgradeable implementation = new MilestoneJobFactoryUpgradeable();
        bytes memory initData = abi.encodeWithSelector(MilestoneJobFactoryUpgradeable.initialize.selector);
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
        factory = MilestoneJobFactoryUpgradeable(address(proxy));
    }

    function test_CreateJob() public {
        // Create a job with 3 milestones, 1 ETH per milestone
        factory.createJob(freelancer, 3, 1 ether);
        
        assertEq(factory.getAllJobs().length, 1);
    }
}