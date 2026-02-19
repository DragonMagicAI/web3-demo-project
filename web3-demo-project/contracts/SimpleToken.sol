// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title SimpleToken - 简单的ERC20代币合约
 * @dev 快乐魔仙 🧚✨ 为黎山 🌄 创建的演示代币
 * @notice 这是一个用于展示web3开发技能的简单ERC20代币
 */
contract SimpleToken {
    // 代币基本信息
    string public name;
    string public symbol;
    uint8 public decimals;
    uint256 public totalSupply;
    
    // 所有者地址
    address public owner;
    
    // 余额映射
    mapping(address => uint256) private _balances;
    
    // 授权映射
    mapping(address => mapping(address => uint256)) private _allowances;
    
    // 事件定义
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event TokensMinted(address indexed to, uint256 amount);
    event TokensBurned(address indexed from, uint256 amount);
    
    // 修饰器：只有所有者可以调用
    modifier onlyOwner() {
        require(msg.sender == owner, "SimpleToken: caller is not the owner");
        _;
    }
    
    /**
     * @dev 构造函数，初始化代币
     * @param _name 代币名称
     * @param _symbol 代币符号
     * @param _decimals 小数位数
     * @param _initialSupply 初始供应量
     */
    constructor(
        string memory _name,
        string memory _symbol,
        uint8 _decimals,
        uint256 _initialSupply
    ) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
        owner = msg.sender;
        
        // 铸造初始供应量给合约部署者
        _mint(msg.sender, _initialSupply);
    }
    
    /**
     * @dev 获取地址余额
     * @param account 要查询的地址
     * @return 余额数量
     */
    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }
    
    /**
     * @dev 转账代币
     * @param to 接收地址
     * @param amount 转账数量
     * @return 是否成功
     */
    function transfer(address to, uint256 amount) public returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }
    
    /**
     * @dev 获取授权额度
     * @param owner 代币所有者
     * @param spender 被授权地址
     * @return 授权额度
     */
    function allowance(address owner, address spender) public view returns (uint256) {
        return _allowances[owner][spender];
    }
    
    /**
     * @dev 授权额度
     * @param spender 被授权地址
     * @param amount 授权数量
     * @return 是否成功
     */
    function approve(address spender, uint256 amount) public returns (bool) {
        _approve(msg.sender, spender, amount);
        return true;
    }
    
    /**
     * @dev 从授权地址转账
     * @param from 代币来源地址
     * @param to 接收地址
     * @param amount 转账数量
     * @return 是否成功
     */
    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        _spendAllowance(from, msg.sender, amount);
        _transfer(from, to, amount);
        return true;
    }
    
    /**
     * @dev 铸造新代币（仅所有者）
     * @param to 接收地址
     * @param amount 铸造数量
     */
    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }
    
    /**
     * @dev 销毁代币
     * @param amount 销毁数量
     */
    function burn(uint256 amount) public {
        _burn(msg.sender, amount);
    }
    
    /**
     * @dev 转移所有权（仅所有者）
     * @param newOwner 新所有者地址
     */
    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "SimpleToken: new owner is the zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }
    
    // 内部函数
    
    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "SimpleToken: transfer from the zero address");
        require(to != address(0), "SimpleToken: transfer to the zero address");
        require(_balances[from] >= amount, "SimpleToken: insufficient balance");
        
        _balances[from] -= amount;
        _balances[to] += amount;
        
        emit Transfer(from, to, amount);
    }
    
    function _approve(address owner, address spender, uint256 amount) internal {
        require(owner != address(0), "SimpleToken: approve from the zero address");
        require(spender != address(0), "SimpleToken: approve to the zero address");
        
        _allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
    }
    
    function _spendAllowance(address owner, address spender, uint256 amount) internal {
        uint256 currentAllowance = allowance(owner, spender);
        require(currentAllowance >= amount, "SimpleToken: insufficient allowance");
        
        _approve(owner, spender, currentAllowance - amount);
    }
    
    function _mint(address to, uint256 amount) internal {
        require(to != address(0), "SimpleToken: mint to the zero address");
        
        totalSupply += amount;
        _balances[to] += amount;
        
        emit Transfer(address(0), to, amount);
        emit TokensMinted(to, amount);
    }
    
    function _burn(address from, uint256 amount) internal {
        require(from != address(0), "SimpleToken: burn from the zero address");
        require(_balances[from] >= amount, "SimpleToken: burn amount exceeds balance");
        
        _balances[from] -= amount;
        totalSupply -= amount;
        
        emit Transfer(from, address(0), amount);
        emit TokensBurned(from, amount);
    }
    
    /**
     * @dev 获取合约信息
     * @return 包含代币信息的字符串
     */
    function getTokenInfo() public view returns (string memory) {
        return string(abi.encodePacked(
            "Token: ", name, " (", symbol, ")\n",
            "Total Supply: ", uint2str(totalSupply), "\n",
            "Decimals: ", uint2str(decimals), "\n",
            "Owner: ", addressToString(owner), "\n",
            "Contract: ", addressToString(address(this))
        ));
    }
    
    // 辅助函数：将uint转换为字符串
    function uint2str(uint256 _i) internal pure returns (string memory) {
        if (_i == 0) {
            return "0";
        }
        uint256 j = _i;
        uint256 length;
        while (j != 0) {
            length++;
            j /= 10;
        }
        bytes memory bstr = new bytes(length);
        uint256 k = length;
        while (_i != 0) {
            k = k - 1;
            uint8 temp = uint8(48 + _i % 10);
            bytes1 b1 = bytes1(temp);
            bstr[k] = b1;
            _i /= 10;
        }
        return string(bstr);
    }
    
    // 辅助函数：将地址转换为字符串
    function addressToString(address _addr) internal pure returns (string memory) {
        bytes32 value = bytes32(uint256(uint160(_addr)));
        bytes memory alphabet = "0123456789abcdef";
        
        bytes memory str = new bytes(42);
        str[0] = '0';
        str[1] = 'x';
        for (uint256 i = 0; i < 20; i++) {
            str[2 + i * 2] = alphabet[uint8(value[i + 12] >> 4)];
            str[3 + i * 2] = alphabet[uint8(value[i + 12] & 0x0f)];
        }
        return string(str);
    }
}