// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {LibAppStorage, AppStorage} from "../libraries/LibAppStorage.sol";
import {LibDiamond} from "../libraries/LibDiamond.sol";

contract StakingInit {
    function init(
        address _stakingToken, 
        address _rewardToken, 
        uint256 _rewardRate, 
        uint256 _lockPeriod, 
        uint256 _penaltyRate
    ) external {
        // Enforce that only the diamond owner can initialize
        LibDiamond.enforceIsContractOwner();
        
        AppStorage storage s = LibAppStorage.layout();
        s.stakingToken = _stakingToken;
        s.rewardToken = _rewardToken;
        s.rewardRate = _rewardRate;
        s.lockPeriod = _lockPeriod;
        s.penaltyRate = _penaltyRate;
        s.lastUpdateTime = block.timestamp;
    }
}