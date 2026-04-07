// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {LibAppStorage, AppStorage} from "../libraries/LibAppStorage.sol";
import {LibDiamond} from "../libraries/LibDiamond.sol";

contract AdminFacet {
    event PoolUpdated(uint256 newRewardRate, uint256 newLockPeriod, uint256 newPenaltyRate);

    // Update pool parameters
    function setPoolParams(uint256 _rewardRate, uint256 _lockPeriod, uint256 _penaltyRate) external {
        LibDiamond.enforceIsContractOwner();
        require(_penaltyRate <= 10000, "Penalty rate too high");
        
        AppStorage storage s = LibAppStorage.layout();
        
        // Update rewards state before changing the rate to avoid breaking math
        if (s.totalStaked > 0) {
            s.rewardPerTokenStored = rewardPerToken();
        }
        s.lastUpdateTime = block.timestamp;
        
        s.rewardRate = _rewardRate;
        s.lockPeriod = _lockPeriod;
        s.penaltyRate = _penaltyRate;

        emit PoolUpdated(_rewardRate, _lockPeriod, _penaltyRate);
    }

    function rewardPerToken() internal view returns (uint256) {
        AppStorage storage s = LibAppStorage.layout();
        if (s.totalStaked == 0) {
            return s.rewardPerTokenStored;
        }
        return s.rewardPerTokenStored + (((block.timestamp - s.lastUpdateTime) * s.rewardRate * 1e18) / s.totalStaked);
    }
}