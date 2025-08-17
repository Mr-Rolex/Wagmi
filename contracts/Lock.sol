// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract WagmiDAO {
    enum ProposalStatus { Pending, Passed, Failed }

    struct Proposal {
        uint id;
        address proposer;
        string description;
        uint approvals;
        uint rejections;
        ProposalStatus status;
        mapping(address => bool) hasVoted;
    }

    mapping(uint => Proposal) public proposals;
    uint public proposalCount;

    mapping(address => bool) public isMember;
    mapping(address => bool) public isAdmin;

    address[3] public admins;
    uint constant REQUIRED_VOTES = 2;

    uint[] public passedProposals;
    uint[] public failedProposals;

  
    constructor() {
        admins.push(msg.sender);
        isAdmin[msg.sender] = true;
    }

    modifier onlyMember() {
        require(isMember[msg.sender] || isAdmin[msg.sender], "Not a DAO member");
        _;
    }

    modifier onlyAdmin() {
        require(isAdmin[msg.sender], "Not an admin");
        _;
    }

    function join_DAO() external {
        require(!isMember[msg.sender], "Already a member");
        require(!isAdmin[msg.sender], "Admin already in DAO");
        isMember[msg.sender] = true;
    }

    function add_Admin(address newAdmin) external onlyAdmin {
        require(!isAdmin[newAdmin], "Already an admin");
        isAdmin[newAdmin] = true;
        admins.push(newAdmin);
    }

    function create_Proposal(string memory description) external onlyMember {
        proposalCount++;
        Proposal storage p = proposals[proposalCount];
        p.id = proposalCount;
        p.proposer = msg.sender;
        p.description = description;
        p.status = ProposalStatus.Pending;
    }

    function vote(uint proposalId, bool approve) external onlyAdmin {
        Proposal storage p = proposals[proposalId];
        require(p.id != 0, "Proposal does not exist");
        require(!p.hasVoted[msg.sender], "Already voted");
        require(p.status == ProposalStatus.Pending, "Proposal closed");

        p.hasVoted[msg.sender] = true;
        if (approve) {
            p.approvals++;
        } else {
            p.rejections++;
        }
        if (p.approvals >= REQUIRED_VOTES) {
            p.status = ProposalStatus.Passed;
            passedProposals.push(proposalId);
        } else if (p.rejections >= REQUIRED_VOTES) {
            p.status = ProposalStatus.Failed;
            failedProposals.push(proposalId);
           
        }

    function remove_Admin(address admin) external onlyAdmin {
        require(isAdmin[admin], "Not an admin");
        isAdmin[admin] = false;
        for (uint i = 0; i < admins.length; i++) {
            if (admins[i] == admin) {
                admins[i] = admins[admins.length - 1];
                admins.pop();
                break;
            }
        }
    }

    function get_Proposal(uint proposalId) external view returns (uint id, address proposer, string memory description, uint approvals, uint rejections, ProposalStatus status) {
        Proposal storage p = proposals[proposalId];
        return (p.id, p.proposer, p.description, p.approvals, p.rejections, p.status);
    }

    function remove_Proposal(uint proposalId) external onlyAdmin {
        require(proposals[proposalId].id != 0, "Proposal does not exist");
        delete proposals[proposalId];
    }

    function get_Passed_Proposals() external view returns (uint[] memory) {
        return passedProposals;
    }

    function get_Failed_Proposals() external view returns (uint[] memory) {
        return failedProposals;
    }
}
