---
type: always
description: C++ 编码偏好（个人，含 UE5 与通用 C++）。always 加载，写 .cpp/.h 文件时遵守。
---

# C++ 编码偏好

## 通用 C++（非 UE 项目）

### 内存与资源

- **优先智能指针**：`std::unique_ptr` 表示独占所有权，`std::shared_ptr` 表示共享。**禁止裸 `new` / `delete`**（`make_unique` / `make_shared` 替代）。
- **RAII 是默认范式**：所有资源（fd / lock / handle / 文件 / 网络）必须封装到带析构的类型。
- **`std::optional` 表示"可能没有"，禁用裸指针 + null 检查**（除非是 ABI 边界）。
- **`std::span` / `std::string_view` 传只读视图**，避免拷贝。

### 语言用法

- **`auto` 用于"一眼看不到类型也行"的场景**（迭代器、lambda 返回值、长模板类型）。可读性优先时仍写明类型。
- **`const` / `constexpr` 默认开**：能 const 不可变就 const，能 constexpr 编译期算就 constexpr。
- **`enum class` 优先于 `enum`**：避免名字污染和隐式转换。
- **`final` / `override` 显式标注**：override 必须写出来；不会被继承的类标 final。
- **不用宏定义常量**：`#define MAX 100` ❌ → `constexpr int kMax = 100;` ✅。宏只在跨平台 / 调试开关 / token 拼接时用。

### 错误处理

- **异常 vs `expected` 二选一**：项目要么全异常，要么全 `std::expected` / `tl::expected`，不要混。
- **不吞异常**：`catch(...) {}` 必须有 log 或 rethrow，禁止静默吞。
- **构造函数失败用异常或工厂**：构造函数内不可能返错值，要么 throw 要么用 `static std::optional<Foo> Create(...)` 工厂。

### 现代 C++ 标准

- **目标 C++20+**：`concepts` / `ranges` / `std::format` / `consteval` 都可用
- **避开过时**：`std::auto_ptr` / `std::bind`（用 lambda 替代）/ `iostream` 长链 `<<` 拼字符串（用 `std::format`）

## UE5 项目专用

### 命名与类型

- **U/A/F/S/E/T 前缀**：UObject 用 `U`，Actor 用 `A`，POD struct 用 `F`，slate widget 用 `S`，enum 用 `E`，模板用 `T`。
- **使用 UE 自带容器**：`TArray<T>` / `TMap<K,V>` / `TSet<T>` / `FString` / `FName` / `FText`，**禁用 `std::vector` / `std::string`** 进 UE 类型（除非纯算法工具函数）。
- **`FName` 用于 ID / 配置 key**，**`FText` 用于面向用户文字**，**`FString` 用于动态拼接 / 临时字符串**。三者别混。

### 内存与生命周期

- **UObject 不要 `new` / `delete`**：用 `NewObject<T>()` / `CreateDefaultSubobject<T>()`，让 GC 管。
- **持有 UObject 引用**：UPROPERTY 强引用 / `TWeakObjectPtr<T>` 弱引用 / `TSoftObjectPtr<T>` 软引用按场景选。**禁止裸 `UObject*` 做成员**（GC 不可见会野指针）。
- **`Cast<T>` 不是 `dynamic_cast`**：失败返回 nullptr，必须 if 检查。

### 反射宏

- **`UCLASS` / `UPROPERTY` / `UFUNCTION` 用最小集**：只暴露真的需要给蓝图 / 反射 / 序列化的成员。每个宏都有性能 / 引用代价。
- **`BlueprintType` / `Blueprintable` 不是默认开**：先想清楚是否真的需要蓝图侧用。
- **`UFUNCTION(BlueprintCallable)` 函数禁止有引用类型 out 参数**（`int32&`），用返回值或者 struct。

### 多人 / 网络

- **改 replication 状态前看 `HasAuthority()`** —— 客户端改了也是白改 + 容易 desync
- **`OnRep_*` 函数里不要做长操作** —— 它在 net update tick 里跑
- **`Server` / `Client` / `NetMulticast` RPC 标注必须显式**

### 性能

- **TArray 提前 `Reserve`**：循环 push 已知 N 时
- **避免每帧 `GetComponentByClass`**：cache 到成员
- **避免裸字符串构造 `FName(TEXT("Foo"))` 在热路径**：用静态 `static FName NAME_Foo(TEXT("Foo"));`
- **蓝图 `Execute_*` 调用比 C++ 直调贵 1~2 个数量级**：性能敏感的循环里别每个元素都调

## 反 pattern

- 在头文件 `using namespace std;`
- 在 UE 头文件用 STL 容器作为 UPROPERTY
- 构造 UObject 时立刻调虚函数（虚表还没建好）
- 多继承（除了纯接口 mix-in）
- `goto`（除了协议解析这种少数 acceptable 场景）

## 优先级

项目的 `.clang-format` / `.clang-tidy` / Build.cs / Coding Standard.md 比本规则优先。
