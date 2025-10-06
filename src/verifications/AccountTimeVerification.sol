// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { IAccountVerification } from 'contracts/verifications/interfaces/IAccountVerification.sol';
import { Ownable } from '@openzeppelin/contracts/access/Ownable.sol';


contract AccountTimeVerification is IAccountVerification, Ownable {
    uint public blocksForVerification;
    bool private blocksForVerificationSet;

    mapping(address => bool) private verificationCreated;
    mapping(address => bool) private verifiedUsers;
    mapping(address => uint) private usersVerificationBlock;

    error UserVerificationCreated(address userAddress);
    error UserNotVerified(address userAddress);

    modifier checkIsVerificationBlocksSet{
        require(blocksForVerificationSet, 'Verification cannot start yet');
        _;
    }

    constructor() Ownable(msg.sender){
        blocksForVerificationSet = false;
    }

    function setBlocksForVerification(uint _blocksForVerification) external onlyOwner {
        require(!blocksForVerificationSet, 'Blocks delays are already set');
        blocksForVerificationSet = true;
        blocksForVerification = _blocksForVerification;
    }

    function isVerificationBlocksSet() external view returns(bool){
        return blocksForVerificationSet;
    }

    function isVerified() external checkIsVerificationBlocksSet view returns (bool) {
        return verifiedUsers[msg.sender];
    }

    function getUserVerificationBlock(address user) external checkIsVerificationBlocksSet view returns (uint) {
        return usersVerificationBlock[user];
    }

    function startVerification() external checkIsVerificationBlocksSet {
        if(verificationCreated[msg.sender]){
            revert UserVerificationCreated(msg.sender);
        }

        usersVerificationBlock[msg.sender] = block.number;
        verificationCreated[msg.sender] = true;
    }

    function verify() external checkIsVerificationBlocksSet returns (bool) {
        if(!verificationCreated[msg.sender] || block.number - usersVerificationBlock[msg.sender] < blocksForVerification){
            revert UserNotVerified(msg.sender);
        }

        verifiedUsers[msg.sender] = true;
        return true;
    }
}
