我要睡了，明天要早起上学，所以我让AI给我写了个16位版本，就不自己写了

我的DOSbox只支持英文，因此文件是纯英文的，包括输入

考虑到makefile在DOS下使用很麻烦（并不是所有人都用的是MASM的完整工具包，比如我），手动编译命令如下

```batch
masm main.asm;
link main.obj;
```