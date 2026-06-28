// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title IBasketFactory
/// @notice On-chain interface for creating creator-made B20 index tokens on Base.
/// @dev This interface is the canonical, public description of the factory call. The
///      backend's hand-written ABI must match this signature (field order + types) exactly,
///      since a mismatch produces a malformed transaction.
interface IBasketFactory {
    /// @notice A single constituent of a basket recipe.
    /// @dev `weightBps` are basis points and must sum to 10_000 across a basket.
    ///      The `v4*` fields pin the exact Uniswap v4 pool key (vs WETH) to route through,
    ///      so swaps cannot be redirected through a malicious copycat pool. These are
    ///      resolved off-chain against a whitelist before ever reaching this call.
    struct Constituent {
        address token;
        uint16 weightBps;
        uint24 v4Fee;
        int24 v4TickSpacing;
        address v4Hooks;
    }

    /// @notice Emitted once a basket's index token (and, eventually, its pool) is deployed.
    event BasketCreated(
        bytes32 indexed basketId,
        address indexed creator,
        address indexed token,
        address pool,
        string xHandle
    );

    /// @notice Deploy a new basket index token for `creator`.
    /// @param salt        Caller-chosen salt (e.g. derived from a tweet id) for determinism.
    /// @param name        ERC20 name of the index token.
    /// @param symbol      ERC20 symbol of the index token.
    /// @param creator     The true on-chain owner/creator (the user, not the relayer).
    /// @param xHandle     The creator's X handle, recorded for attribution.
    /// @param constituents Already-resolved, whitelisted constituents (weights sum to 100%).
    /// @return basketId   Deterministic id binding the salt to the creator.
    /// @return token      The deployed index token address.
    /// @return pool       The basket's pool address (see implementation notes).
    function createBasket(
        bytes32 salt,
        string calldata name,
        string calldata symbol,
        address creator,
        string calldata xHandle,
        Constituent[] calldata constituents
    ) external returns (bytes32 basketId, address token, address pool);
}
