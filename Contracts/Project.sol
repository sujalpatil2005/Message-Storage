// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title Message Storage
 * @dev Store and retrieve messages on blockchain with user association
 */
contract Project {
    
    // Structure to represent a message
    struct Message {
        uint256 id;
        address sender;
        string content;
        uint256 timestamp;
    }
    
    // State variables
    uint256 private messageCounter;
    mapping(uint256 => Message) private messages;
    mapping(address => uint256[]) private userMessages;
    
    // Events
    event MessageStored(
        uint256 indexed messageId,
        address indexed sender,
        string content,
        uint256 timestamp
    );
    
    /**
     * @dev Store a new message on the blockchain
     * @param _content The message content to store
     */
    function storeMessage(string memory _content) external {
        require(bytes(_content).length > 0, "Message content cannot be empty");
        require(bytes(_content).length <= 500, "Message too long (max 500 characters)");
        
        messageCounter++;
        
        Message storage newMessage = messages[messageCounter];
        newMessage.id = messageCounter;
        newMessage.sender = msg.sender;
        newMessage.content = _content;
        newMessage.timestamp = block.timestamp;
        
        userMessages[msg.sender].push(messageCounter);
        
        emit MessageStored(messageCounter, msg.sender, _content, block.timestamp);
    }
    
    /**
     * @dev Retrieve a specific message by ID
     * @param _messageId The ID of the message to retrieve
     * @return id Message ID
     * @return sender Address of the message sender
     * @return content Message content
     * @return timestamp When the message was stored
     */
    function retrieveMessage(uint256 _messageId) external view returns (
        uint256 id,
        address sender,
        string memory content,
        uint256 timestamp
    ) {
        require(_messageId > 0 && _messageId <= messageCounter, "Message does not exist");
        
        Message storage message = messages[_messageId];
        return (
            message.id,
            message.sender,
            message.content,
            message.timestamp
        );
    }
    
    /**
     * @dev Get message history for a specific user
     * @param _user The address of the user
     * @return Array of message IDs sent by the user
     */
    function getUserMessageHistory(address _user) external view returns (uint256[] memory) {
        return userMessages[_user];
    }
    
    /**
     * @dev Get total number of messages stored
     * @return Total message count
     */
    function getTotalMessages() external view returns (uint256) {
        return messageCounter;
    }
    
    /**
     * @dev Get the latest messages (last N messages)
     * @param _count Number of latest messages to retrieve (max 10)
     * @return ids Array of message IDs
     * @return senders Array of sender addresses
     * @return contents Array of message contents
     * @return timestamps Array of timestamps
     */
    function getLatestMessages(uint256 _count) external view returns (
        uint256[] memory ids,
        address[] memory senders,
        string[] memory contents,
        uint256[] memory timestamps
    ) {
        require(_count > 0 && _count <= 10, "Count must be between 1 and 10");
        
        uint256 actualCount = _count;
        if (messageCounter < _count) {
            actualCount = messageCounter;
        }
        
        ids = new uint256[](actualCount);
        senders = new address[](actualCount);
        contents = new string[](actualCount);
        timestamps = new uint256[](actualCount);
        
        for (uint256 i = 0; i < actualCount; i++) {
            uint256 messageId = messageCounter - i;
            Message storage message = messages[messageId];
            
            ids[i] = message.id;
            senders[i] = message.sender;
            contents[i] = message.content;
            timestamps[i] = message.timestamp;
        }
    }
}
