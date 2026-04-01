// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import {ERC20Votes} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Votes.sol";
import {LibStaking} from "./libraries/LibStaking.sol";

contract StakingReceiptToken is ERC20, ERC20Permit, ERC20Votes {
    address public diamond;
    bool public initialized;
    
    modifier onlyDiamond() {
        require(msg.sender == diamond, "Only diamond can call");
        _;
    }
    
    constructor() 
        ERC20("Staking Receipt Token", "stkTOKEN") 
        ERC20Permit("Staking Receipt Token") 
    {
        diamond = msg.sender;
    }
    
    function mint(address to, uint256 stakingAmount) external onlyDiamond {
        uint256 shares = _convertToShares(stakingAmount);
        _mint(to, shares);
    }
    
    
    function burn(address from, uint256 shares) external onlyDiamond {
        _burn(from, shares);
    }
    
    function _convertToShares(uint256 stakingAmount) internal view returns (uint256) {
        uint256 totalStaked = LibStaking.stakingStorage().totalStaked;
        uint256 totalShares = totalSupply();
        
        if (totalShares == 0 || totalStaked == 0) {
            return stakingAmount; // 1:1 initial ratio
        }
        
        // shares = (stakingAmount * totalShares) / totalStaked
        return (stakingAmount * totalShares) / totalStaked;
    }
    
    
    function convertToAssets(uint256 shares) public view returns (uint256) {
        uint256 totalStaked = LibStaking.stakingStorage().totalStaked;
        uint256 totalShares = totalSupply();
        
        if (totalShares == 0 || totalStaked == 0) {
            return shares; // 1:1 initial ratio
        }
        
    
        return (shares * totalStaked) / totalShares;
    }
    
    
    function exchangeRate() public view returns (uint256) {
        uint256 totalStaked = LibStaking.stakingStorage().totalStaked;
        uint256 totalShares = totalSupply();
        
        if (totalShares == 0 || totalStaked == 0) {
            return 1e18; // 1:1
        }
        
        return (totalStaked * 1e18) / totalShares;
    }
    
    // Override required functions for ERC20Votes
    function _afterTokenTransfer(address from, address to, uint256 amount) 
        internal override(ERC20, ERC20Votes) 
    {
        super._afterTokenTransfer(from, to, amount);
    }
    
    function _mint(address to, uint256 amount) 
        internal override(ERC20, ERC20Votes) 
    {
        super._mint(to, amount);
    }
    
    function _burn(address account, uint256 amount) 
        internal override(ERC20, ERC20Votes) 
    {
        super._burn(account, amount);
    }
}