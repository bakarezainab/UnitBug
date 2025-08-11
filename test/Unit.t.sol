// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/BalanceChecker.sol";

contract BalanceCheckerTest is Test {
    BalanceChecker public balanceChecker;
    
    function setUp() public {
        balanceChecker = new BalanceChecker();
    }
    
    function testFundsLockedWhenBalanceChanges() public {
        // Deposit 1 ETH
        vm.deal(address(this), 1 ether);
        balanceChecker.deposit{value: 1 ether}();
        
        // Send 0.1 ETH directly to contract (not through deposit)
        (bool sent,) = address(balanceChecker).call{value: 0.1 ether}("");
        require(sent, "Failed to send ETH");
        
        // Verify the balance mismatch
        assertTrue(address(balanceChecker).balance != balanceChecker.totalDeposited(), 
            "Balance should mismatch");
        
        // Try to withdraw - should fail because balance != totalDeposited
        vm.expectRevert(bytes("Balance mismatch"));
        balanceChecker.withdraw(0.5 ether);
        
        // Verify funds are locked
        assertEq(balanceChecker.totalDeposited(), 1 ether, "Total deposited should remain 1 ether");
        assertEq(address(balanceChecker).balance, 1.1 ether, "Contract balance should be 1.1 ether");
    }
}