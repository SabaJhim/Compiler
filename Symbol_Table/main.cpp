#include <bits/stdc++.h>

using namespace std;

ofstream outputFile;

class SymbolInfo
{
private:
    string name;
    string type;

public:
    SymbolInfo *SymbolPointer;
    int position = 0;

    SymbolInfo(string name = " ", string type = " ", SymbolInfo *Pointer = nullptr)
    {
        this->name = name;
        this->type = type;
        SymbolPointer = Pointer;
    }
    ~SymbolInfo()
    {
        delete SymbolPointer;
    }

    string getName()
    {
        return this->name;
    }

    void setName(string name)
    {
        this->name = name;
    }

    string getType()
    {
        return this->type;
    }

    void setType(string type)
    {
        this->type = type;
    }
};

SymbolInfo *CreateNode(string name, string type, SymbolInfo *next = NULL)
{
    SymbolInfo *temp = new SymbolInfo;
    temp->setName(name);
    temp->setType(type);
    temp->SymbolPointer = next;
    return temp;
}

class ScopeTable
{
public:
    int tableSize;
    ScopeTable *parentScope;
    string tableId;
    SymbolInfo **HashTable;
    bool global = false;
    int childCount = 0;

    ScopeTable(int n = 1, ScopeTable *parentPointer = nullptr, string tableId = " ")
    {
        tableSize = n;
        HashTable = new SymbolInfo *[n];
        for (int i = 0; i < tableSize; i++)
        {
            HashTable[i] = new SymbolInfo;
        }
        parentScope = parentPointer;
        this->tableId = tableId;
    }

    ~ScopeTable()
    {

        for (int i = 0; i < tableSize; i++)
        {
            delete HashTable[i];
        }
        delete[] HashTable;
    }

    unsigned long long hash(const string strName)
    {

        const unsigned char *str = reinterpret_cast<const unsigned char *>(strName.c_str());
        {
            unsigned long long hash = 0;
            int c;

            while (c = *str++)
            {
                hash = c + (hash << 6) + (hash << 16) - hash;

            }

            return hash%tableSize;
        }
    }

    void setGlobal()
    {
        global = true;
    }

    SymbolInfo *FindThisScope(string str)
    {
        int hashValue = hash(str);
        SymbolInfo *temp = HashTable[hashValue];

        if (temp->getName() == " ")
        {

            return nullptr;
        }
        else
        {
            while (temp != nullptr)
            {
                if (temp->getName() == str)
                {
                    cout <<"\t'"<< str << "'"
                         << " found at position <" << hashValue + 1 << ", " << temp->position << ">"
                         << " of ScopeTable# " << this->tableId << endl;
                    outputFile <<"\t'"<< str << "'"
                               << " found at position <" << hashValue + 1 << ", " << temp->position << ">"
                               << " of ScopeTable# " << this->tableId << endl;
                    return temp;
                }
                temp = temp->SymbolPointer;
            }
        }
        return nullptr;
    }

    SymbolInfo *FindSimple(string str)
    {
        int hashValue = hash(str);
        SymbolInfo *temp = HashTable[hashValue];

        if (temp->getName() == " ")
        {

            return nullptr;
        }
        else
        {
            while (temp != nullptr)
            {
                if (temp->getName() == str)
                {
                    return temp;
                }
                temp = temp->SymbolPointer;
            }
        }
        return nullptr;
    }

    bool Insert(string name, string type)
    {
        SymbolInfo *temp = FindSimple(name);
        int hashValue = hash(name);
        int pos = 1;
        if (temp == nullptr)
        {
            if (HashTable[hashValue]->getName() == " ")
            {
                HashTable[hashValue]->setName(name);
                HashTable[hashValue]->setType(type);
                HashTable[hashValue]->position = 1;
            }
            else
            {


                SymbolInfo *temp1 = HashTable[hashValue];
                pos = 2;
                while (temp1->SymbolPointer != nullptr)
                {
                    temp1 = temp1->SymbolPointer;
                    pos++;
                }
                temp1->SymbolPointer = CreateNode(name, type, nullptr);
                temp1->SymbolPointer->position = pos;
            }

            cout <<"\tInserted  at position <" << hashValue + 1 << ","
                 << " " << pos << ">"
                 << " of ScopeTable# " << this->tableId << endl;
            outputFile <<"\tInserted  at position <" << hashValue + 1 << ","
                       << " " << pos << ">"
                       << " of ScopeTable# " << this->tableId << endl;

            return true;
        }
        else
        {
            cout <<"\t"<<"'" <<name<<"'" << " already exists in the current ScopeTable# " << this->tableId << endl;
            outputFile <<"\t"<<"'"<< name<<"'" << " already exists in the current ScopeTable# " << this->tableId << endl;
            return false;
        }
    }

    bool deleteObject(string name)
    {
        int hashValue = hash(name);
        SymbolInfo *temp = HashTable[hashValue];

        if (FindSimple(name) == nullptr)
        {
            cout <<"\tNot found in the current ScopeTable# " << this->tableId << endl;
            outputFile <<"\tNot found in the current ScopeTable# " << this->tableId << endl;
            return false;
        }

        else if (temp->getName() == " ")
        {
            cout <<"\tNot found in the current ScopeTable# " << this->tableId << endl;
            outputFile <<"\tNot found in the current ScopeTable# " << this->tableId << endl;
            return false;
        }
        else if (temp->getName() != " " && temp->SymbolPointer == nullptr)
        {
            HashTable[hashValue]->setName(" ");
            HashTable[hashValue]->setType(" ");

            cout <<"\tDeleted " <<"'"<< name<<"'" << " from position "
                 << "<" << hashValue + 1 << ", " << HashTable[hashValue]->position << ">"
                 << " of ScopeTable# " << this->tableId << endl;
            outputFile <<"\tDeleted " << "'"<<name <<"'" <<" from position "
                       << "<" << hashValue + 1 << ", " << HashTable[hashValue]->position << ">"
                       << " of ScopeTable# " << this->tableId << endl;
            return true;
        }
        else
        {
            if (HashTable[hashValue]->getName() == name)
            {
                if (HashTable[hashValue]->SymbolPointer != nullptr)
                {
                    HashTable[hashValue] = HashTable[hashValue]->SymbolPointer;
                }

                cout <<"\tDeleted " <<"'"<< name<<"'" << " from position "
                     << "<" << hashValue + 1 << ", " << HashTable[hashValue]->position-1 << ">"
                     << " of ScopeTable# " << this->tableId << endl;

                outputFile <<"\tDeleted " <<"'"<< name<<"'" << " from position "
                           << "<" << hashValue + 1 << ", " << HashTable[hashValue]->position-1 << ">"
                           << " of ScopeTable# " << this->tableId << endl;

                SymbolInfo *temp1 = HashTable[hashValue];
                while (temp1 != nullptr)
                {
                    temp1->position = temp1->position - 1;
                    temp1 = temp1->SymbolPointer;
                }
                return true;
            }
            else
            {
                int posit;
                while (temp != nullptr)
                {
                    if (temp->SymbolPointer->getName() == name)
                    {
                        posit = temp->SymbolPointer->position;
                        temp->SymbolPointer = temp->SymbolPointer->SymbolPointer;
                        SymbolInfo *temp2 = temp->SymbolPointer;
                        while (temp2 != nullptr)
                        {
                            temp2->position = temp2->position - 1;
                            temp2 = temp2->SymbolPointer;
                        }
                        break;
                    }
                    temp = temp->SymbolPointer;
                }
                cout <<"\tDeleted " <<"'"<< name <<"'"<< " from position "
                     << "<" << hashValue + 1 << ", " << posit << ">"
                     << " of ScopeTable# " << this->tableId << endl;
                outputFile <<"\tDeleted " <<"'" <<name <<"'"<< " from position "
                           << "<" << hashValue + 1 << ", " << posit << ">"
                           << " of ScopeTable# " << this->tableId << endl;
                return true;
            }
        }
    }



    void printScopeTable()
    {
        for (int i = 0; i < tableSize; i++)
        {
            if (HashTable[i]->getName() == " ")
            {
                cout <<"\t"<<i + 1 << endl;
                outputFile <<"\t"<< i + 1 << endl;
            }
            else
            {
                cout <<"\t"<< i + 1 << " "
                     << "--> "
                     << "(" << HashTable[i]->getName() << "," << HashTable[i]->getType() << ")";
                outputFile <<"\t" << i + 1 << " "
                           << "--> "
                           << "(" << HashTable[i]->getName() << "," << HashTable[i]->getType() << ")";
                SymbolInfo *temp = HashTable[i]->SymbolPointer;
                while (temp != nullptr)
                {
                    cout << " --> "
                         << "(" << temp->getName() << "," << temp->getType() << ")";
                    outputFile << " --> "
                               << "(" << temp->getName() << "," << temp->getType() << ")";
                    temp = temp->SymbolPointer;
                }
                cout << endl;
                outputFile << endl;
            }
        }
    }
};

class SymbolTable
{
public:
    ScopeTable *current;
    int bucketSize;
    int size;

    SymbolTable(int n = 1)
    {
        bucketSize = n;
        current = nullptr;
        size = 0;
    }

    ~SymbolTable()
    {
        while (current != nullptr)
        {
            ScopeTable *temp = current;
            current = current->parentScope;
            delete temp;
        }
        size = 0;
    }

    void EnterScope()
    {
        if (size == 0)
        {
            current = new ScopeTable(bucketSize, nullptr, "1");
            cout <<"\tScopeTable# 1 created" << endl;
            outputFile <<"\tScopeTable# 1 created" << endl;
            current->setGlobal();
            size++;
        }
        else
        {

            current->childCount = current->childCount + 1;
            current = new ScopeTable(bucketSize, current, current->tableId + "." + to_string(current->childCount));
            size++;
            cout <<"\tScopeTable# " << current->tableId << " created" << endl;
            outputFile <<"\tScopeTable# " << current->tableId << " created" << endl;
        }
    }

    void ExitScope()
    {
        if (size == 1)
        {
            cout <<"\tScopeTable# 1 cannot be deleted" << endl;
            outputFile <<"\tScopeTable# 1 cannot be deleted" << endl;
        }
        else
        {
            ScopeTable *temp = current->parentScope;
            cout <<"\tScopeTable# " << current->tableId << " deleted" << endl;
            outputFile <<"\tScopeTable# " << current->tableId << " deleted" << endl;
            delete current;
            current = temp;
            size--;
        }
    }

    bool Insert(string str, string type)
    {
        bool success = current->Insert(str, type);
        return success;
    }

    bool Remove(string str)
    {
        bool success = current->deleteObject(str);
        return success;
    }

    SymbolInfo *LookUp(string str)
    {
        ScopeTable *temp = current;
        while (temp != nullptr)
        {
            SymbolInfo *success = temp->FindThisScope(str);
            if (success != nullptr)
            {
                return success;
            }
            else
            {
                temp = temp->parentScope;
            }
        }
        cout << "\t'" << str << "'"
             << " not found in any of the ScopeTables" << endl;
        outputFile <<"\t'" << str << "'"
                   << " not found in any of the ScopeTables" << endl;
        return nullptr;
    }

    void printCurrentScope()
    {
        cout <<"\tScopeTable# " << current->tableId << endl;
        outputFile <<"\tScopeTable# " << current->tableId << endl;
        current->printScopeTable();
    }

    void printAllScope()
    {
        ScopeTable *temp = current;

        while (temp != nullptr)
        {
            cout <<"\tScopeTable# " << temp->tableId << endl;
            outputFile <<"\tScopeTable# " << temp->tableId << endl;
            temp->printScopeTable();
            temp = temp->parentScope;
        }
    }
};



const int MAX_TOKENS = 4;




int main()
{
    int n;
    int commandCount = 1;
    ifstream inputFile("input.txt");
     outputFile.open("output.txt");

    if (!inputFile)
    {
        cout << "Error in opening input file" << endl;
        return 1;
    }

    inputFile >> n;

    string tokens[MAX_TOKENS];
    SymbolTable MainObj(n);
    MainObj.EnterScope();
    string line;

    while (getline(inputFile, line))
    {
        istringstream iss(line);

        int tokenCount = 0;
        while ( tokenCount<MAX_TOKENS && iss>>tokens[tokenCount])
        {
            tokenCount++;

        }

        if (tokenCount > 0)
        {
            string command = tokens[0];

            if (command == "I")
            {
                if (tokenCount == 3)
                {
                    cout << "Cmd " << commandCount << ": " << command << " " << tokens[1] << " " << tokens[2] << endl;
                    outputFile << "Cmd " << commandCount << ": " << command << " " << tokens[1] << " " << tokens[2] << endl;
                    bool ans = MainObj.Insert(tokens[1], tokens[2]);
                    commandCount++;
                }
                else
                {

                    cout<<"Cmd "<<commandCount<<": "<<line<<endl;
                    outputFile<<"Cmd "<<commandCount<<": "<<line<<endl;
                    cout << "\tWrong number of arguments for the command I" << endl;
                    outputFile << "\tWrong number of arguments for the command I" << endl;
                    commandCount++;
                }
            }
            else if (command == "P")
            {
                if (tokenCount == 2)
                {
                    if (tokens[1] == "A")
                    {
                        cout << "Cmd " << commandCount << ": " << command << " " << tokens[1] << endl;
                        outputFile << "Cmd " << commandCount << ": " << command << " " << tokens[1] << endl;
                        MainObj.printAllScope();
                    }
                    else if (tokens[1] == "C")
                    {
                        cout << "Cmd " << commandCount << ": " << command << " " << tokens[1] << endl;
                        outputFile << "Cmd " << commandCount << ": " << command << " " << tokens[1] << endl;
                        MainObj.printCurrentScope();
                    }
                    else
                    {
                        cout << "Cmd " << commandCount << ": " << command << " " << tokens[1] << endl;
                        cout << "\tInvalid argument for the command P" << endl;
                        outputFile << "Cmd " << commandCount << ": " << command << " " << tokens[1] << endl;
                        outputFile << "\tInvalid argument for the command P" << endl;
                    }
                    commandCount++;
                }
                else
                {

                    cout<<"Cmd "<<commandCount<<": "<<line<<endl;
                    outputFile<<"Cmd "<<commandCount<<": "<<line<<endl;
                    cout << "\tWrong number of arguments for the command P" << endl;
                    outputFile << "\tWrong number of arguments for the command P" << endl;
                    commandCount++;
                }
            }
            else if (command == "D")
            {
                if (tokenCount == 2)
                {
                    cout << "Cmd " << commandCount << ": " << command << " " << tokens[1] << endl;
                    outputFile << "Cmd " << commandCount << ": " << command << " " << tokens[1] << endl;
                    bool ans = MainObj.Remove(tokens[1]);
                }
                else
                {

                    cout<<"Cmd "<<commandCount<<": "<<line<<endl;
                    outputFile<<"Cmd "<<commandCount<<": "<<line<<endl;
                    cout << "\tWrong number of arguments for the command D" << endl;
                    outputFile << "\tWrong number of arguments for the command D" << endl;
            }
             commandCount++;
        }
            else if (command == "L")
            {
                if (tokenCount == 2)
                {
                    cout << "Cmd " << commandCount << ": " << command << " " << tokens[1] << endl;
                    outputFile << "Cmd " << commandCount << ": " << command << " " << tokens[1] << endl;
                    SymbolInfo *temp = MainObj.LookUp(tokens[1]);
                }
                else
                {

                    cout<<"Cmd "<<commandCount<<": "<<line<<endl;
                    outputFile<<"Cmd "<<commandCount<<": "<<line<<endl;
                    cout << "\tWrong number of arguments for the command L" << endl;
                    outputFile << "\tWrong number of arguments for the command L" << endl;

            }
             commandCount++;
    }
            else if (command == "S")
            {
                if (tokenCount == 1)
                {
                    cout << "Cmd " << commandCount << ": " << command << endl;
                    outputFile << "Cmd " << commandCount << ": " << command << endl;
                    MainObj.EnterScope();
                    commandCount++;
                }
                else
                {

                    cout<<"Cmd "<<commandCount<<": "<<line<<endl;
                    outputFile<<"Cmd "<<commandCount<<": "<<line<<endl;
                    cout << "\tWrong number of arguments for the command S" << endl;
                    outputFile << "\tWrong number of arguments for the command S" << endl;
                    commandCount++;
            }
    }
            else if (command == "E")
            {
                if (tokenCount == 1)
                {
                    cout << "Cmd " << commandCount << ": " << command << endl;
                    outputFile << "Cmd " << commandCount << ": " << command << endl;
                    MainObj.ExitScope();
                    commandCount++;
                }
                else
                {

                    cout<<"Cmd "<<commandCount<<": "<<line<<endl;
                    outputFile<<"Cmd "<<commandCount<<": "<<line<<endl;
                    cout << "\tWrong number of arguments for the command E" << endl;
                    outputFile << "\tWrong number of arguments for the command E" << endl;
                    commandCount++;
            }
}
            else if (command == "Q")
            {
                if (tokenCount == 1)
                {
                    cout << "Cmd " << commandCount << ": " << command << endl;
                    outputFile << "Cmd " << commandCount << ": " << command << endl;
                    while (MainObj.current->global == false)
                    {
                        MainObj.ExitScope();
                    }
                    cout << "\tScopeTable# 1 deleted" << endl;
                    outputFile << "\tScopeTable# 1 deleted" << endl;
                    break;
                }
                else
                {

                    cout<<"Cmd "<<commandCount<<": "<<line<<endl;
                    outputFile<<"Cmd "<<commandCount<<": "<<line<<endl;
                    cout << "\tWrong number of arguments for the command Q" << endl;
                    outputFile << "\tWrong number of arguments for the command Q" << endl;
                    commandCount++;
            }
            }
            else
            {
                cout << "\tUnknown command: " << command << endl;
                outputFile << "\tUnknown command: " << command << endl;
                 commandCount++;
            }
        }
    }

    inputFile.close();

    return 0;
}





