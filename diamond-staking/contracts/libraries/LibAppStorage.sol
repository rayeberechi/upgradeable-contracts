// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

struct UserInfo {
    uint256 amount;          // Staked amount
    uint256 rewardDebt;      // Reward debt for calculation
    uint256 pendingRewards;  // Accumulated pending rewards
    uint256 stakeTime;       // Timestamp when staked
}

struct AppStorage {
    // Core pool parameters
    address stakingToken;
    address rewardToken;
    uint256 rewardRate;      // Rewards per second
    uint256 lockPeriod;      // Lock period in seconds
    uint256 penaltyRate;     // Penalty percentage in basis points (e.g., 1000 = 10%)
    
    // Pool state
    uint256 lastUpdateTime;
    uint256 rewardPerTokenStored;
    uint256 totalStaked;
    
    // User state
    mapping(address => UserInfo) userInfo;
}

library LibAppStorage {
    function layout() internal pure returns (AppStorage storage l) {
        assembly {
            l.slot := 0
        }
    }
}