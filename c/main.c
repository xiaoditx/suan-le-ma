#include <stdio.h>
#include <string.h>
#include <windows.h>

#define BUF_SIZE 256

int main(void)
{
    /* 切换代码页到UTF-8，否则输入是ANSI
    和源码里的 UTF-8 字面量比较会不匹配 */
    SetConsoleCP(CP_UTF8);
    SetConsoleOutputCP(CP_UTF8);

    char input[BUF_SIZE];

    while (1)
    {
        // 读取失败就退出
        if (scanf("%255s", input) != 1) break;
        if (strcmp(input, "你有没有驾照？") == 0) puts("有");
        else if (strcmp(input, "有就请出示驾照") == 0) puts("算了嘛警官");
        else break;
    }

    return 0;
}