// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title BasketToken
/// @notice Minimal ERC20 for a Basket B20 index token.
/// @dev Self-contained (no external deps) so the reference contracts compile standalone.
///      Mint/burn are restricted to the `manager` — in the full system this is the basket
///      pool, which mints shares on deposit and burns them on redeem. The factory deploys
///      the token and sets the manager once.
contract BasketToken {
    string public name;
    string public symbol;
    uint8 public constant decimals = 18;

    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    /// @notice The factory that deployed this token.
    address public immutable factory;
    /// @notice The only address allowed to mint/burn shares (set once by the factory).
    address public manager;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    error OnlyFactory();
    error OnlyManager();
    error ManagerAlreadySet();

    constructor(string memory _name, string memory _symbol) {
        name = _name;
        symbol = _symbol;
        factory = msg.sender;
    }

    /// @notice Wire the manager (the basket pool) exactly once.
    function setManager(address _manager) external {
        if (msg.sender != factory) revert OnlyFactory();
        if (manager != address(0)) revert ManagerAlreadySet();
        manager = _manager;
    }

    function mint(address to, uint256 amount) external {
        if (msg.sender != manager) revert OnlyManager();
        totalSupply += amount;
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    function burn(address from, uint256 amount) external {
        if (msg.sender != manager) revert OnlyManager();
        balanceOf[from] -= amount;
        totalSupply -= amount;
        emit Transfer(from, address(0), amount);
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        uint256 allowed = allowance[from][msg.sender];
        if (allowed != type(uint256).max) {
            allowance[from][msg.sender] = allowed - amount;
        }
        _transfer(from, to, amount);
        return true;
    }

    function _transfer(address from, address to, uint256 amount) internal {
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }
}
