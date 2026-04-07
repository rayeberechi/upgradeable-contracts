// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {CrowdfundingUpgradeable} from "../src/CrowdfundingUpgradeable.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract CrowdfundingUpgradeableTest is Test {
    CrowdfundingUpgradeable public crowdfunding;

    function setUp() public {
        CrowdfundingUpgradeable implementation = new CrowdfundingUpgradeable();
        
        // Initialize with a 10 ETH goal and 7 days duration
        bytes memory initData = abi.encodeWithSelector(CrowdfundingUpgradeable.initialize.selector, 10 ether, 7 days);
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
        crowdfunding = CrowdfundingUpgradeable(address(proxy));
    }

    function test_Contribute() public {
        crowdfunding.contribute{value: 1 ether}();
        
        assertEq(crowdfunding.totalRaised(), 1 ether);
        assertEq(crowdfunding.contributions(address(this)), 1 ether);
    }
}