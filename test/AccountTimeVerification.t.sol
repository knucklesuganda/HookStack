// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "forge-std/Test.sol";
import { AccountTimeVerification } from "contracts/verifications/AccountTimeVerification.sol";


contract AccountTimeVerificationTest is Test {
    AccountTimeVerification verifier;
    address user1 = address(0xAA);
    address user2 = address(0xBB);
    uint constant BLOCK_DELAY = 100;

    function setUp() public {
        verifier = new AccountTimeVerification();
    }

    // ----------------------------------
    // DEPLOYMENT & INITIALIZATION
    // ----------------------------------

    function testInitialState() public view {
        assertEq(verifier.blocksForVerification(), 0);
        assertEq(verifier.isVerificationBlocksSet(), false);
    }

    function testCannotStartBeforeBlocksSet() public {
        vm.expectRevert(bytes("Verification cannot start yet"));
        vm.prank(user1);
        verifier.startVerification();
    }

    function testSetBlocksForVerificationOnce() public {
        verifier.setBlocksForVerification(BLOCK_DELAY);
        assertEq(verifier.blocksForVerification(), BLOCK_DELAY);

        vm.expectRevert(bytes("Blocks delays are already set"));
        verifier.setBlocksForVerification(5);
    }

    // ----------------------------------
    // VERIFICATION FLOW
    // ----------------------------------

    function testStartVerificationAndCheckBlock() public {
        verifier.setBlocksForVerification(BLOCK_DELAY);

        vm.startPrank(user1);
        verifier.startVerification();
        vm.stopPrank();

        uint blockNum = block.number;
        uint userBlock = verifier.getUserVerificationBlock(user1);
        assertEq(userBlock, blockNum);
    }

    function testCannotStartTwice() public {
        verifier.setBlocksForVerification(BLOCK_DELAY);

        vm.prank(user1);
        verifier.startVerification();

        vm.expectRevert(abi.encodeWithSelector(
            bytes4(keccak256("UserVerificationCreated(address)")),
            user1
        ));
        vm.prank(user1);
        verifier.startVerification();
    }

    function testCannotVerifyTooEarly() public {
        verifier.setBlocksForVerification(BLOCK_DELAY);

        vm.prank(user1);
        verifier.startVerification();

        vm.roll(block.number + BLOCK_DELAY - 1);
        vm.expectRevert(abi.encodeWithSelector(
            bytes4(keccak256("UserNotVerified(address)")),
            user1
        ));
        vm.prank(user1);
        verifier.verify();
    }

    function testVerifyAfterEnoughBlocks() public {
        verifier.setBlocksForVerification(BLOCK_DELAY);

        vm.prank(user1);
        verifier.startVerification();

        vm.roll(block.number + BLOCK_DELAY + 1);
        vm.prank(user1);
        bool result = verifier.verify();

        assertTrue(result, "verify should return true");

        vm.prank(user1);
        bool isV = verifier.isVerified();
        assertTrue(isV, "user should be verified");
    }

    function testCannotVerifyWithoutStart() public {
        verifier.setBlocksForVerification(BLOCK_DELAY);

        vm.expectRevert(abi.encodeWithSelector(
            bytes4(keccak256("UserNotVerified(address)")),
            user1
        ));
        vm.prank(user1);
        verifier.verify();
    }

    // ----------------------------------
    // MULTIPLE USERS
    // ----------------------------------

    function testIndependentUserVerification() public {
        verifier.setBlocksForVerification(BLOCK_DELAY);

        vm.prank(user1);
        verifier.startVerification();

        vm.roll(block.number + BLOCK_DELAY + 1);

        vm.prank(user1);
        verifier.verify();

        // user2 should still be unverified
        vm.prank(user2);
        bool verified2 = verifier.isVerified();
        assertFalse(verified2, "user2 should not be verified");
    }
}
