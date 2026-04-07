// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../contracts/Diamond.sol";
import "../contracts/facets/DiamondCutFacet.sol";
import "../contracts/facets/DiamondLoupeFacet.sol";
import "../contracts/facets/OwnershipFacet.sol";
import "../contracts/facets/StakingFacet.sol";
import "../contracts/facets/AdminFacet.sol";
import "../contracts/upgradeInitializers/StakingInit.sol";

// Minimal mock ERC20 for testing
contract MockERC20 {
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    function mint(address to, uint256 amount) external { balanceOf[to] += amount; }
    
    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        return true;
    }

    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool) {
        require(balanceOf[sender] >= amount, "Insufficient balance");
        require(allowance[sender][msg.sender] >= amount, "Insufficient allowance");
        allowance[sender][msg.sender] -= amount;
        balanceOf[sender] -= amount;
        balanceOf[recipient] += amount;
        return true;
    }
    
    // Fallback so the contract accepts normal calls without reverting
    function transfer(address recipient, uint256 amount) external returns (bool) {
        require(balanceOf[msg.sender] >= amount, "Insufficient balance");
        balanceOf[msg.sender] -= amount;
        balanceOf[recipient] += amount;
        return true;
    }
}

contract DiamondDeployerTest is Test {
    Diamond diamond;
    DiamondCutFacet dCutFacet;
    DiamondLoupeFacet dLoupe;
    OwnershipFacet ownerF;
    StakingFacet stakingF;
    AdminFacet adminF;
    StakingInit stakingInit;

    MockERC20 stakeToken;
    MockERC20 rewardToken;

    function setUp() public {
        stakeToken = new MockERC20();
        rewardToken = new MockERC20();

        dCutFacet = new DiamondCutFacet();
        diamond = new Diamond(address(this), address(dCutFacet));
        dLoupe = new DiamondLoupeFacet();
        ownerF = new OwnershipFacet();
        stakingF = new StakingFacet();
        adminF = new AdminFacet();
        stakingInit = new StakingInit();

        IDiamondCut.FacetCut[] memory cut = new IDiamondCut.FacetCut[](4);

        cut[0] = IDiamondCut.FacetCut({
            facetAddress: address(dLoupe),
            action: IDiamondCut.FacetCutAction.Add,
            functionSelectors: getLoupeSelectors()
        });
        cut[1] = IDiamondCut.FacetCut({
            facetAddress: address(ownerF),
            action: IDiamondCut.FacetCutAction.Add,
            functionSelectors: getOwnershipSelectors()
        });
        cut[2] = IDiamondCut.FacetCut({
            facetAddress: address(stakingF),
            action: IDiamondCut.FacetCutAction.Add,
            functionSelectors: getStakingSelectors()
        });
        cut[3] = IDiamondCut.FacetCut({
            facetAddress: address(adminF),
            action: IDiamondCut.FacetCutAction.Add,
            functionSelectors: getAdminSelectors()
        });

        bytes memory initData = abi.encodeWithSelector(
            StakingInit.init.selector,
            address(stakeToken),
            address(rewardToken),
            100, // rewardRate
            86400, // 1 day lock
            1000 // 10% penalty
        );

        IDiamondCut(address(diamond)).diamondCut(cut, address(stakingInit), initData);
    }

    function testStaking() public {
        StakingFacet staking = StakingFacet(address(diamond));

        stakeToken.mint(address(this), 1000 ether);
        stakeToken.approve(address(diamond), 1000 ether);

        staking.stake(100 ether);
        vm.warp(block.timestamp + 100);

        uint256 earned = staking.earned(address(this));
        assertTrue(earned > 0, "Should have earned rewards");
    }

    // --- PURE SOLIDITY SELECTOR GENERATORS (No FFI/JS Needed!) ---

    function getLoupeSelectors() internal pure returns (bytes4[] memory) {
        bytes4[] memory selectors = new bytes4[](4);
        selectors[0] = DiamondLoupeFacet.facets.selector;
        selectors[1] = DiamondLoupeFacet.facetFunctionSelectors.selector;
        selectors[2] = DiamondLoupeFacet.facetAddresses.selector;
        selectors[3] = DiamondLoupeFacet.facetAddress.selector;
        return selectors;
    }

    function getOwnershipSelectors() internal pure returns (bytes4[] memory) {
        bytes4[] memory selectors = new bytes4[](2);
        selectors[0] = OwnershipFacet.transferOwnership.selector;
        selectors[1] = OwnershipFacet.owner.selector;
        return selectors;
    }

    function getStakingSelectors() internal pure returns (bytes4[] memory) {
        bytes4[] memory selectors = new bytes4[](4);
        selectors[0] = StakingFacet.stake.selector;
        selectors[1] = StakingFacet.withdraw.selector;
        selectors[2] = StakingFacet.claimRewards.selector;
        selectors[3] = StakingFacet.earned.selector;
        return selectors;
    }

    function getAdminSelectors() internal pure returns (bytes4[] memory) {
        bytes4[] memory selectors = new bytes4[](1);
        selectors[0] = AdminFacet.setPoolParams.selector;
        return selectors;
    }
}