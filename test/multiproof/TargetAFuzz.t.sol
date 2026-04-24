// SPDX-License-Identifier: MIT
pragma solidity 0.8.15;

import { AggregateVerifier } from "src/multiproof/AggregateVerifier.sol";
import { Claim, GameStatus } from "src/dispute/lib/Types.sol";

import { BaseTest } from "./BaseTest.t.sol";

/// @title Target A — single Foundry fuzz entrypoint for `AggregateVerifier.verifyProposalProof`.
/// @dev Install: `./scripts/bootstrap-contracts.sh` then `cd contracts && forge test --match-contract TargetAFuzzTest`
///      See `base-azul/docs/fuzz-target-A.md`.
contract TargetAFuzzTest is BaseTest {
    /// @notice TEE-initialized game; fuzz only the trailing body byte(s) of a minimal ZK second proof.
    ///         `MockVerifier` accepts any calldata — we stress `AggregateVerifier` state updates + `_verifyZkProof` plumbing.
    function testFuzz_minimalZkSecondProof(uint8 body) public {
        currentL2BlockNumber += BLOCK_INTERVAL;
        Claim rootClaim = Claim.wrap(keccak256(abi.encode(currentL2BlockNumber)));
        bytes memory teeProof = _generateProof("target-a-tee", AggregateVerifier.ProofType.TEE);
        AggregateVerifier game = _createAggregateVerifierGame(
            TEE_PROVER, rootClaim, currentL2BlockNumber, address(anchorStateRegistry), teeProof
        );

        assertEq(game.proofCount(), 1);

        bytes memory payload = abi.encodePacked(uint8(AggregateVerifier.ProofType.ZK), body);

        vm.prank(ZK_PROVER);
        game.verifyProposalProof(payload);

        assertEq(game.proofCount(), 2);
        assertEq(game.zkProver(), ZK_PROVER);
        assertEq(uint8(game.status()), uint8(GameStatus.IN_PROGRESS));
    }
}
