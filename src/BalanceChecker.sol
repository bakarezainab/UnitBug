// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract BalanceChecker {
    uint256 public totalDeposited;
    
    function deposit() external payable {
        totalDeposited += msg.value;
    }
    
    function withdraw(uint256 amount) external {
        // Unnecessary balance check that can lock funds
        require(address(this).balance == totalDeposited, "Balance mismatch");
        
        // This check is what we actually need
        require(amount <= totalDeposited, "Insufficient funds");
        
        totalDeposited -= amount;
        payable(msg.sender).transfer(amount);
    }
}