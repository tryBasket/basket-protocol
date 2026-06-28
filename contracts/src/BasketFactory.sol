// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IBasketFactory} from "./interfaces/IBasketFactory.sol";
import {BasketToken} from "./BasketToken.sol";

/// @title BasketFactory
/// @notice Deploys creator-made B20 index tokens on Base.
/// @dev Design notes (mirrors the off-chain system):
///      - Relayer model: an account holding the creator role submits `createBasket` on a
///        user's behalf after the backend has validated the recipe off-chain. The `creator`
///        argument is recorded as the true on-chain owner; `msg.sender` is only the relayer.
///      - Defense in depth: even though the backend validates, the factory independently
///        re-checks constituent count and that weights sum to 10_000 bps. Never trust input.
///      - Whitelist/recipe resolution lives off-chain (private backend); the factory takes
///        already-resolved constituent data (canonical token + pinned v4 pool key).
///
///      SCAFFOLD: Uniswap v4 pool deployment/wiring is intentionally left as a marked TODO.
///      This reference deploys the index token deterministically and emits `BasketCreated`;
///      the pool address is returned as `address(0)` until the v4 integration lands. Do not
///      deploy to mainnet without completing it and obtaining an audit.
contract BasketFactory is IBasketFactory {
    uint256 internal constant TOTAL_BPS = 10_000;
    uint256 internal constant MAX_CONSTITUENTS = 10;

    /// @notice Admin can grant/revoke the creator (relayer) role.
    address public admin;
    /// @notice Accounts allowed to call `createBasket` (the relayer wallet[s]).
    mapping(address => bool) public hasCreatorRole;
    /// @notice basketId => deployed index token.
    mapping(bytes32 => address) public tokenOf;

    event CreatorRoleGranted(address indexed account);
    event CreatorRoleRevoked(address indexed account);
    event AdminTransferred(address indexed previousAdmin, address indexed newAdmin);

    error NotAdmin();
    error NotCreatorRole();
    error BadConstituentCount();
    error WeightsMustSumTo100();
    error ZeroToken();
    error ZeroAddress();
    error BasketExists();

    modifier onlyAdmin() {
        if (msg.sender != admin) revert NotAdmin();
        _;
    }

    constructor(address _admin) {
        if (_admin == address(0)) revert ZeroAddress();
        admin = _admin;
        hasCreatorRole[_admin] = true;
        emit AdminTransferred(address(0), _admin);
        emit CreatorRoleGranted(_admin);
    }

    function transferAdmin(address newAdmin) external onlyAdmin {
        if (newAdmin == address(0)) revert ZeroAddress();
        emit AdminTransferred(admin, newAdmin);
        admin = newAdmin;
    }

    function grantCreatorRole(address account) external onlyAdmin {
        if (account == address(0)) revert ZeroAddress();
        hasCreatorRole[account] = true;
        emit CreatorRoleGranted(account);
    }

    function revokeCreatorRole(address account) external onlyAdmin {
        hasCreatorRole[account] = false;
        emit CreatorRoleRevoked(account);
    }

    /// @inheritdoc IBasketFactory
    function createBasket(
        bytes32 salt,
        string calldata name,
        string calldata symbol,
        address creator,
        string calldata xHandle,
        Constituent[] calldata constituents
    ) external returns (bytes32 basketId, address token, address pool) {
        if (!hasCreatorRole[msg.sender]) revert NotCreatorRole();
        if (creator == address(0)) revert ZeroAddress();

        uint256 n = constituents.length;
        if (n == 0 || n > MAX_CONSTITUENTS) revert BadConstituentCount();

        uint256 totalBps;
        for (uint256 i; i < n; ++i) {
            if (constituents[i].token == address(0)) revert ZeroToken();
            totalBps += constituents[i].weightBps;
        }
        if (totalBps != TOTAL_BPS) revert WeightsMustSumTo100();

        // basketId binds the salt to the creator, matching the backend's mental model
        // (keccak(salt, creator)): deterministic and unique per (salt, creator) pair.
        basketId = keccak256(abi.encodePacked(salt, creator));
        if (tokenOf[basketId] != address(0)) revert BasketExists();

        // Deterministic deployment so the token address can be predicted off-chain.
        BasketToken bt = new BasketToken{salt: basketId}(name, symbol);
        token = address(bt);
        tokenOf[basketId] = token;

        // TODO(v4): deploy + initialize the Uniswap v4 pool for this basket and wire it as
        // the token manager via `bt.setManager(pool)`. Until then `pool` is address(0).
        pool = address(0);

        emit BasketCreated(basketId, creator, token, pool, xHandle);
    }

    /// @notice Predict the index token address for a (salt, creator) before creation.
    function predictToken(bytes32 salt, address creator, string calldata name, string calldata symbol)
        external
        view
        returns (address)
    {
        bytes32 id = keccak256(abi.encodePacked(salt, creator));
        bytes32 initCodeHash = keccak256(
            abi.encodePacked(type(BasketToken).creationCode, abi.encode(name, symbol))
        );
        bytes32 data = keccak256(abi.encodePacked(bytes1(0xff), address(this), id, initCodeHash));
        return address(uint160(uint256(data)));
    }
}
