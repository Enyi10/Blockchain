// In this file going to write a code for specific for the Token function 

/** Working on Smart Environment Blockchain - Waste Management is the theme */
// In this file demonstrating the token rewards for smart environment scenarios
// This project is design for the educational purpose

// SPDX-License-Identifier: MIT

//  Solidity compiler version ^0.8.20;
pragma solidity ^0.8.20;

// ERC20 Token for Rewards

// creating a class for Green Token
contract GreenToken{
    string public name = "GreenToken"; // create a token name
    string public symbol = 'GT'; // create a token symbol
    uint8 public decimals = 18; // create a token decimals
    uint256 public totalSupply; // create a total supply for the given token 

    // mapping function is used to store each address's token balance
    mapping(address => uint256) public balanceOf;
    // in the below code event will be emitted whenever the tokens are transferred
    event Transfer(address indexed from, address indexed to, uint256 value);

    // create a constructor function to runs only once during the time of deployment
    constructor(){
        // Mint initial supply to contract deployer
        uint256 initialSupply = 1000000*(10 ** uint256(decimals));

        // assign all tokens to the deployer
        balanceOf[msg.sender] = initialSupply;
        totalSupply = initialSupply;
        // using the transfer function to emit the transfer event from "zero address" to deployer
        emit Transfer(address(0), msg.sender, initialSupply);
    }

    // using the transfer function to send tokens to another address
    function transfer(address _to, uint256 _value) public returns(bool){
        require(balanceOf[msg.sender] >= _value, "Not enough tokens"); // this require function will ensure the sender has enough tokens
        require(_to != address(0), "Invalid address"); // in this require function it will ensure the recipient address is valid
        balanceOf[msg.sender] -= _value; // this will ensure the amount will subtract from sender's balance 
        balanceOf[_to] += _value; // this will ensure the amount will add to recipient's balance

        emit Transfer(msg.sender, _to, _value);
        return true; 
    }
}

 
// Smart Environment Contract
// Creating a class of Smart Environment 

contract SmartEnvironment{
    // in this contract going to take a Token reference
    GreenToken public greenToken;
    // this is a constructor used to take address of deployed token contract
    constructor(address tokenAddress){
        greenToken = GreenToken(tokenAddress);
    }

    // writing a program for Entity Registration 
    enum EntityType {None, Citizen, Sensor}  // used to represent entity types
    // creating a custom struct to store entity details
    struct Entity{
        // there are 4 different entity which is used to store name, location, entityType and isRegistered. 
        string name;  
        string location;
        EntityType entityType; 
        bool isRegistered;
    }

    // it is used for mapping from wallet address to entity details
    mapping(address => Entity) public entities;
    event EntityRegistered(address indexed user, string name, string location, EntityType entityType); // in this statement new entities will be register
    modifier onlyUnregistered(){
        require(!entities[msg.sender].isRegistered, "Already Registered");_; 
    } // this modifier will allow to add only unregistered users if any user is already registered then it will highlight the user. 

    modifier onlyRegistered(){
        require(entities[msg.sender].isRegistered, "Not registered");_;
    } // this modifier will allow only registered users
    

    // in this function the program in written in such a way so that citizen can register their details. 
    function registerCitizen(string memory _name, string memory _location) public onlyUnregistered {
        entities[msg.sender] = Entity(_name, _location, EntityType.Citizen, true); // to save citizen details in mapping
        emit EntityRegistered(msg.sender, _name, _location, EntityType.Citizen);
    }

    // this is a function used for sensors to register 
    function registerSensor(string memory _name, string memory _location) public onlyUnregistered {
        entities[msg.sender] = Entity(_name, _location, EntityType.Sensor, true); // save sensor details in mapping
        emit EntityRegistered(msg.sender, _name, _location, EntityType.Sensor);
    }

    
// to create a struct to store waste reports which is provided by citizens

    struct WasteReport{
        address reporter;  // used to store citizen's wallet address
        string description; // used to store report description  
        string location; // used to store location of waste
        uint256 timestamp; // this wil submit the time report 
    }
    
    // this array will be used to store all waste reports
    WasteReport[] public wasteReports;
    event WasteReportSubmitted(address indexed reporter, string description, string location, uint256 timestamp); // it will emitted when a waste report is submitted

    // this function is used to submit a waste report which is provided by the citizens
    function submitWasteReport(string memory _description, string memory _location) public onlyRegistered {
        require(entities[msg.sender].entityType == EntityType.Citizen, "Only citizens can report"); // it will ensure only citizens can submit the reports

        wasteReports.push(WasteReport(msg.sender, _description, _location, block.timestamp)); // this push method will add report to the wasteReports array 

        emit WasteReportSubmitted(msg.sender, _description, _location, block.timestamp); // emit event for report submission

        greenToken.transfer(msg.sender, 10*(10**18)); // reward used to citizen with 10 GreenTokens
    }

    // used to store sensor readings
    struct SensorReading{
        address sensor; // used to add sensor's wallet address
        uint256 fillLevel; // this will show the dustbin fill level in percentage (0-100)
        uint256 timestamp; // this will read the time and this will submit the time reading
    }

    SensorReading[] public sensorReadings;  // dynamic array to store all sensor readings
    event SensorReadingSubmitted(address indexed sensor, uint256 fillLevel, uint256 timestamp); // this event emitted when a sensor reading is submitted. 

    // creating a function used for sensors to submit dustbin fill readings. 
    function submitSensorReading(uint256 _fillLevel) public onlyRegistered {
        require(entities[msg.sender].entityType == EntityType.Sensor, "Only sensors can submit readings"); // it will ensure only sensors can submit readings
        require(_fillLevel <=100, "Invalid fill level");
        sensorReadings.push(SensorReading(msg.sender, _fillLevel, block.timestamp)); // this will ensure that the reading will add to the sensorReadings array. 
        emit SensorReadingSubmitted(msg.sender, _fillLevel, block.timestamp); // emit event for sensor reading submission. 
    }

    // Helper function - 
    function getWasteReportCount() public view returns (uint256) {
        return wasteReports.length;
    }
    function getSensorReadingCount() public view returns (uint256) {
        return sensorReadings.length;
    }
}

