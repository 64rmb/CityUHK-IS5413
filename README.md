# Fecom Inc. E-commerce Database System

> **Team**: Artificial Idiot  
> **Members**: Siyan LIU, Jiayang GUO, Runyu ZHANG, Wenjie ZHENG, Yipeng LIAN 
> **Course**: Database Systems / IS5413 Project  
> **Technology Stack**: MySQL, SQL, Python (Data Preprocessing), MySQL Workbench

---

## 🎯 项目概述

本项目为 **Fecom Inc.** —— 一家总部位于德国柏林的 B2C 电商平台 —— 设计并实现了一个 **符合第三范式**（3NF）的高性能关系型数据库系统。系统完整覆盖 **客户管理、商品目录、订单交易、物流跟踪、评论反馈** 等核心业务流程，支持高并发、强一致性与灵活分析，为平台的日常运营与商业智能提供坚实数据基础。

截至 2024 年，Fecom Inc. 已积累：
- **102,727 名** 唯一客户  
- **99,441 笔** 成功订单  
- **3,095 位** 活跃卖家  
- **115,880 件** 商品记录

---

## 🛠️ 技术选型：为什么选择 MySQL？

| 考量维度 | 选择理由 |
|--------|--------|
| **事务一致性** | InnoDB 引擎完整支持 ACID，防止超卖、支付不一致等问题 |
| **高并发性能** | 行级锁 + 高效索引 + 查询优化器，支撑大促流量 |
| **可扩展性** | 支持主从复制、读写分离，未来可通过分库分表水平扩展 |
| **生态系统** | 开源、社区活跃、工具链成熟（如 Workbench、MySQL Shell） |
| **安全性** | 支持 SSL 加密、细粒度权限控制、审计日志 |

---

## 🗃️ 数据库设计

### 核心实体关系（ER 模型）
- **Customer** ←→ **Order** ←→ **Product**
- **Seller** → **Product**
- **Customer / Seller** → **Location**（通过邮政编码关联）
- **Order** → **Review**

### 7 张核心表（3NF 规范化）
| 表名 | 功能说明 |
|------|--------|
| `Location` | 存储城市、国家、经纬度等地理信息（主键：PostalCode） |
| `Customer` | 用户身份、性别、出生年份、首次下单时间 |
| `Seller` | 卖家名称与地理位置 |
| `Product` | 商品类别、价格、尺寸、重量、所属卖家 |
| `Order` | 订单全生命周期（下单、支付、发货、交付时间戳） |
| `Order_Product` | 订单-商品多对多关联表（复合主键） |
| `Review` | 用户评分与评论内容（关联订单） |

---

## 🔐 权限管理（基于角色的访问控制 RBAC）

| 角色 | 权限 | 访问方式 |
|------|------|--------|
| **Admin** | 所有表的 `ALL PRIVILEGES` | 直接操作 |
| **Data Analyst** | 全库 `SELECT, INSERT` | 支持报表与数据导入 |
| **Customer** | 仅能查询 `v_customer_dashboard` 视图 | 查看个人订单/商品/评论 |
| **Seller** | 可读写 `v_seller_management` 视图 | 管理商品、查看销量与评分 |

> ✅ 通过 **视图**（View）封装多表关联，既提升查询效率，又保障数据隔离与隐私安全。

---

## ⚙️ 核心功能亮点

### 1. **数据预处理**（Python）
- 清洗 7 类原始 CSV 数据
- 转换年龄 → 出生年、标准化日期格式
- 消除空值与传递依赖，确保 3NF 合规
- 输出结构化 CSV 用于批量导入

### 2. **高效数据加载**
- 使用 `LOAD DATA INFILE` 批量导入
- 临时关闭外键检查（`FOREIGN_KEY_CHECKS=0`）提升速度
- 自动匹配字段与编码（UTF-8MB4）

### 3. **复杂业务操作支持**
- **安全删除用户**：级联清除订单、评论、关联记录（事务回滚保障）
- **恶意评论清理**：按评分、关键词、日期精准过滤
- **动态调价策略**：对热销品（>50 销量）自动提价 15%
- **高价值客户优先处理**：消费 >$1000 的订单标记为 `priority_processing`

### 4. **分析视图**（Analytical Views）
| 视图名 | 用途 |
|-------|------|
| `CustomerOrderSummary` | 客户价值画像（总消费、平均评分、最近下单） |
| `TopSellingProducts` | 按利润排序的热销商品榜 |
| `SellerPerformance` | 卖家绩效看板（订单量、配送时效、客户数） |
| `MonthlySalesAnalytics` | 按月 & 类别的销售趋势分析 |

### 5. **存储过程**（Stored Procedures）
- `SafeDeleteCustomer()`：合规删除用户（GDPR）
- `BulkAdjustProductPrices()`：按品类批量调价
- `UpdateOrderToShipped()`：标准化发货流程
- `SafeDeleteMaliciousReviews()`：带预览的评论审核

### 6. **高性能索引策略**
- 共创建 **20+ 个 B-tree 索引**
- 关键复合索引示例：
  - `(CustomerID, PurchaseDatetime)` → 客户行为分析
  - `(Category, Price)` → 商品筛选/排序
  - `(Status, EstimatedDeliveryDate)` → 物流监控
