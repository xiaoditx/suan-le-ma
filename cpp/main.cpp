#include <iostream>
#include <string>
#include <windows.h>

// 这C++代码简单到我都懒得写注释
int main()
{
    // 好把这个得写，切换代码页到UTF-8
    // 否则输入是ANSI，拿去和代码里的UTF-8比较肯定不匹配
    SetConsoleCP(CP_UTF8);
    SetConsoleOutputCP(CP_UTF8);
    
    std::string input;
    while (true)
    {
        std::cin >> input;
        if(input == "你有没有驾照？"){
            std::cout << "有" << std::endl;
        } else if(input == "有就请出示驾照"){
            std::cout << "算了嘛警官" << std::endl;
        } else break;
    }
    
    return 0;
}