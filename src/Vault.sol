// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/*//////////////////////////////////////////////////////////////
                             ERRORS
//////////////////////////////////////////////////////////////*/
error Vault__NotLinkToken(address caller);
error Vault__TransferFailed();
error Vault__ZeroAddress();

/*//////////////////////////////////////////////////////////////
                         INTERFACES
//////////////////////////////////////////////////////////////*/
interface ILinkToken {
    function totalSupply() external view returns (uint256);
    function name() external view returns (string memory);
    function decimals() external view returns (uint8);
    function symbol() external view returns (string memory);
    function balanceOf(address owner) external view returns (uint256);
    function transfer(address to, uint256 value) external returns (bool);
    function approve(address spender, uint256 value) external returns (bool);
    function allowance(
        address owner,
        address spender
    ) external view returns (uint256);
    function transferFrom(
        address from,
        address to,
        uint256 value
    ) external returns (bool);
    function transferAndCall(
        address to,
        uint256 value,
        bytes calldata
    ) external returns (bool);
}
/**
 * @title Vault
 * @author Kevin
 * @notice Receives LINK deposits through the ERC-677 transferAndCall callback and lets depositors withdraw them again.
 * @dev Deposits are credited only in onTokenTransfer, which must be called by the LINK token contract itself; direct calls revert.
 *      A plain ERC-20 transfer moves tokens into this contract without crediting any deposit, because it produces no callback.
 */
contract Vault {
    /*//////////////////////////////////////////////////////////////
                             STATE VARIABLES
    //////////////////////////////////////////////////////////////*/
    mapping(address => uint256) public deposits;
    ILinkToken public immutable i_linkToken;

    /*//////////////////////////////////////////////////////////////
                             EVENTS
    //////////////////////////////////////////////////////////////*/
    event Deposited(address indexed sender, uint256 value);
    event Withdrawn(address indexed sender, uint256 value);

    /*//////////////////////////////////////////////////////////////
                             FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    constructor(address _linkTokenAddress) {
        if (_linkTokenAddress == address(0)) revert Vault__ZeroAddress();
        i_linkToken = ILinkToken(_linkTokenAddress);
    }
    function onTokenTransfer(
        address _sender,
        uint256 _value,
        bytes calldata
    ) external {
        if (msg.sender != address(i_linkToken)) {
            revert Vault__NotLinkToken(msg.sender);
        }
        deposits[_sender] += _value;
        emit Deposited(msg.sender, _value);
    }
    function withdraw(uint256 _value) public {
        deposits[msg.sender] -= _value;
        bool success = i_linkToken.transfer(msg.sender, _value);
        if (!success) {
            revert Vault__TransferFailed();
        }
        emit Withdrawn(msg.sender, _value);
    }
}
