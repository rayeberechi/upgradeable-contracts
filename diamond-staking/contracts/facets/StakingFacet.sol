// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {LibAppStorage, AppStorage, UserInfo} from "../libraries/LibAppStorage.sol";
import {IERC20} from "../interfaces/IERC20.sol";

contract StakingFacet {
    event Staked(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount, uint256 penalty);
    event RewardsClaimed(address indexed user, uint256 amount);

    function rewardPerToken() public view returns (uint256) {
        AppStorage storage s = LibAppStorage.layout();
        if (s.totalStaked == 0) return s.rewardPerTokenStored;
        return s.rewardPerTokenStored + (((block.timestamp - s.lastUpdateTime) * s.rewardRate * 1e18) / s.totalStaked);
    }

    function earned(address account) public view returns (uint256) {
        AppStorage storage s = LibAppStorage.layout();
        UserInfo storage user = s.userInfo[account];
        return user.pendingRewards + ((user.amount * (rewardPerToken() - user.rewardDebt)) / 1e18);
    }

    function _updateReward(address account) internal {
        AppStorage storage s = LibAppStorage.layout();
        s.rewardPerTokenStored = rewardPerToken();
        s.lastUpdateTime = block.timestamp;

        if (account != address(0)) {
            UserInfo storage user = s.userInfo[account];
            user.pendingRewards = earned(account);
            user.rewardDebt = s.rewardPerTokenStored;
        }
    }

    function stake(uint256 amount) external {
        require(amount > 0, "Cannot stake 0");
        _updateReward(msg.sender);

        AppStorage storage s = LibAppStorage.layout();
        UserInfo storage user = s.userInfo[msg.sender];

        require(IERC20(s.stakingToken).transferFrom(msg.sender, address(this), amount), "Transfer failed");

        user.amount += amount;
        user.stakeTime = block.timestamp;
        s.totalStaked += amount;

        emit Staked(msg.sender, amount);
    }

    function withdraw(uint256 amount) external {
        require(amount > 0, "Cannot withdraw 0");
        _updateReward(msg.sender);

        AppStorage storage s = LibAppStorage.layout();
        UserInfo storage user = s.userInfo[msg.sender];
        require(user.amount >= amount, "Insufficient staked balance");

        uint256 penalty = 0;
        if (block.timestamp < user.stakeTime + s.lockPeriod) {
            penalty = (amount * s.penaltyRate) / 10000;
        }

        user.amount -= amount;
        s.totalStaked -= amount;
        
        uint256 withdrawAmount = amount - penalty;
        require(IERC20(s.stakingToken).transfer(msg.sender, withdrawAmount), "Transfer failed");

        emit Withdrawn(msg.sender, withdrawAmount, penalty);
    }

    function claimRewards() external {
        _updateReward(msg.sender);
        
        AppStorage storage s = LibAppStorage.layout();
        UserInfo storage user = s.userInfo[msg.sender];
        
        uint256 reward = user.pendingRewards;
        require(reward > 0, "No rewards to claim");

        user.pendingRewards = 0;
        require(IERC20(s.rewardToken).transfer(msg.sender, reward), "Transfer failed");

        emit RewardsClaimed(msg.sender, reward);
    }
}