-- ============================================================================
-- WebAppToy_DB - Portable SQL Server Script (Schema + Seed Data)
-- Huong dan su dung:
--   1. Mo SQL Server Management Studio (SSMS) -> Connect vao SQL Server.
--   2. Nhan New Query -> Dan toan bo noi dung file nay -> Nhan Execute (F5).
--   3. Script tu tao DB [WebAppToy_DB] theo duong dan mac dinh cua may nguoi chay
--      (khong co FILENAME cung, khong sysdiagrams, khong lock phien ban SQL).
-- ============================================================================

IF DB_ID(N'WebAppToy_DB') IS NULL
BEGIN
    CREATE DATABASE [WebAppToy_DB];
END
GO

USE [WebAppToy_DB];
GO

-- Xoa bang cu neu chay lai script (theo dung thu tu khoa ngoai)
IF OBJECT_ID(N'dbo.UserRolesMapping', N'U') IS NOT NULL DROP TABLE [dbo].[UserRolesMapping];
IF OBJECT_ID(N'dbo.OrderDetail', N'U') IS NOT NULL DROP TABLE [dbo].[OrderDetail];
IF OBJECT_ID(N'dbo.Product', N'U') IS NOT NULL DROP TABLE [dbo].[Product];
IF OBJECT_ID(N'dbo.[Order]', N'U') IS NOT NULL DROP TABLE [dbo].[Order];
IF OBJECT_ID(N'dbo.Users', N'U') IS NOT NULL DROP TABLE [dbo].[Users];
IF OBJECT_ID(N'dbo.RoleMaster', N'U') IS NOT NULL DROP TABLE [dbo].[RoleMaster];
IF OBJECT_ID(N'dbo.Category', N'U') IS NOT NULL DROP TABLE [dbo].[Category];
GO

-- ============================================================================
-- 1. CREATE TABLES & CONSTRAINTS
-- ============================================================================
CREATE TABLE [dbo].[Category] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [CatName] NVARCHAR(50) NOT NULL,
    CONSTRAINT [PK_Category] PRIMARY KEY CLUSTERED ([Id] ASC)
);
GO

CREATE TABLE [dbo].[RoleMaster] (
    [ID] INT IDENTITY(1,1) NOT NULL,
    [RoleName] VARCHAR(50) NULL,
    CONSTRAINT [PK_RoleMaster] PRIMARY KEY CLUSTERED ([ID] ASC)
);
GO

CREATE TABLE [dbo].[Users] (
    [ID] INT IDENTITY(1,1) NOT NULL,
    [UserName] VARCHAR(50) NULL,
    [UserPassword] VARCHAR(255) NULL,
    [FullName] NVARCHAR(100) NULL,
    [Email] VARCHAR(100) NULL,
    CONSTRAINT [PK_Users] PRIMARY KEY CLUSTERED ([ID] ASC)
);
GO

CREATE TABLE [dbo].[Order] (
    [OrderId] INT IDENTITY(1,1) NOT NULL,
    [OrderName] NVARCHAR(50) NULL,
    [OrderDate] DATE NULL,
    [PaymentType] NVARCHAR(50) NULL,
    [Status] NVARCHAR(50) NULL,
    [CustomerName] NVARCHAR(100) NULL,
    [CustomerPhone] NVARCHAR(15) NULL,
    [CustomerEmail] NVARCHAR(100) NULL,
    [CustomerAddress] NVARCHAR(250) NULL,
    CONSTRAINT [PK_Order] PRIMARY KEY CLUSTERED ([OrderId] ASC)
);
GO

CREATE TABLE [dbo].[Product] (
    [ProId] INT IDENTITY(1,1) NOT NULL,
    [ProName] NVARCHAR(100) NOT NULL,
    [ProImage] NVARCHAR(100) NULL,
    [ProImage2] NVARCHAR(100) NULL,
    [ProImage3] NVARCHAR(100) NULL,
    [ProPrice] DECIMAL(18, 2) NOT NULL,
    [ProOldPrice] DECIMAL(18, 2) NULL,
    [ProShortDescription] NVARCHAR(250) NULL,
    [ProLongDescription] NVARCHAR(MAX) NULL,
    [CatId] INT NULL,
    CONSTRAINT [PK_Product] PRIMARY KEY CLUSTERED ([ProId] ASC),
    CONSTRAINT [FK_Product_Category] FOREIGN KEY ([CatId]) REFERENCES [dbo].[Category]([Id])
);
GO

CREATE TABLE [dbo].[OrderDetail] (
    [OrderId] INT NOT NULL,
    [ProductId] INT NOT NULL,
    [Price] DECIMAL(18, 2) NULL,
    [Quantity] INT NULL,
    CONSTRAINT [PK_OrderDetail] PRIMARY KEY CLUSTERED ([OrderId] ASC, [ProductId] ASC),
    CONSTRAINT [FK_OrderDetail_Order] FOREIGN KEY ([OrderId]) REFERENCES [dbo].[Order]([OrderId]),
    CONSTRAINT [FK_OrderDetail_Product] FOREIGN KEY ([ProductId]) REFERENCES [dbo].[Product]([ProId])
);
GO

CREATE TABLE [dbo].[UserRolesMapping] (
    [ID] INT IDENTITY(1,1) NOT NULL,
    [UserID] INT NOT NULL,
    [RoleID] INT NOT NULL,
    CONSTRAINT [PK_UserRolesMapping] PRIMARY KEY CLUSTERED ([ID] ASC),
    CONSTRAINT [FK_UserRolesMapping_Users] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users]([ID]),
    CONSTRAINT [FK_UserRolesMapping_RoleMaster] FOREIGN KEY ([RoleID]) REFERENCES [dbo].[RoleMaster]([ID])
);
GO

-- ============================================================================
-- 2. SEED DATA
-- ============================================================================
SET IDENTITY_INSERT [dbo].[Category] ON;
INSERT INTO [dbo].[Category] ([Id], [CatName]) VALUES (1, N'Mô hình');
INSERT INTO [dbo].[Category] ([Id], [CatName]) VALUES (2, N'Đồ chơi xả stress');
INSERT INTO [dbo].[Category] ([Id], [CatName]) VALUES (3, N'Gấu bông & Búp bê');
INSERT INTO [dbo].[Category] ([Id], [CatName]) VALUES (4, N'Đồ chơi trí tuệ');
INSERT INTO [dbo].[Category] ([Id], [CatName]) VALUES (5, N'Máy chơi game mini');
INSERT INTO [dbo].[Category] ([Id], [CatName]) VALUES (6, N'Đồ chơi lắp ráp');
INSERT INTO [dbo].[Category] ([Id], [CatName]) VALUES (7, N'Hộp mù (Blind Box)');
SET IDENTITY_INSERT [dbo].[Category] OFF;
GO

SET IDENTITY_INSERT [dbo].[Product] ON;
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (1, N'Miku Búp Bê', N'Toy/1.jpg', N'Toy/1.jpg', N'Toy/1.jpg', 320.00, 380.00, N'Búp bê Hatsune Miku dễ thương.', N'Búp bê Hatsune Miku chất liệu vải mềm mịn, tạo hình chibi sắc nét, thích hợp trưng bày hoặc làm quà tặng. \n Đồ chơi lùn như bạn', 3);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (2, N'Gundam Miku', N'Toy/2.jpg', N'Toy/2.jpg', N'Toy/2.jpg', 450.00, 520.00, N'Mô hình Gundam phiên bản Miku.', N'Mô hình lắp ráp phong cách Gundam kết hợp phối màu Hatsune Miku độc đáo, khớp cử động linh hoạt. \Miku miku mí~~', 1);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (3, N'Hộp Gundam', N'Toy/3.jpg', N'Toy/3.jpg', N'Toy/3.jpg', 590.00, 650.00, N'Bộ mô hình lắp ráp Gundam nguyên hộp.', N'Bộ kit lắp ráp Gundam nguyên hộp đầy đủ phụ kiện, chi tiết sắc sảo dành cho người sưu tầm mô hình. \n đồ chơi thử thách lòng kiên nhẫn và khéo tay', 6);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (4, N'Máy Chơi Game', N'Toy/4.jpg', N'Toy/4.jpg', N'Toy/4.jpg', 290.00, 350.00, N'Máy chơi game cầm tay mini.', N'Máy chơi game cầm tay nhỏ gọn tích hợp nhiều trò chơi cổ điển giải trí mọi lúc mọi nơi. \n', 5);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (5, N'Gấu Bông Creeper', N'Toy/5.jpg', N'Toy/5.jpg', N'Toy/5.jpg', 180.00, 220.00, N'Gấu bông Creeper Minecraft.', N'Thú nhồi bông hình nhân vật Creeper trong Minecraft, bông mềm êm ái, đường may chắc chắn. \n Đừng lại gần, nổ đó!', 3);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (6, N'Lò Xo Đồ Chơi', N'Toy/6.jpg', N'Toy/6.jpg', N'Toy/6.jpg', 45.00, 60.00, N'Lò xo cầu vồng thư giãn.', N'Đồ chơi lò xo nhiều màu sắc đàn hồi tốt, giúp giải trí và giảm căng thẳng cho trẻ em. \n Chơi một hồi nó trói bạn đấy', 2);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (7, N'Đồ Chơi Nút Ấn', N'Toy/7.jpg', N'Toy/7.jpg', N'Toy/7.jpg', 75.00, 95.00, N'Đồ chơi bấm nút xả stress.', N'Đồ chơi nút ấn phản hồi nhanh vui nhộn, nhỏ gọn dễ mang theo giải trí hằng ngày. \n Chơi shit cực kì vui, nãy ấn vào shit', 2);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (8, N'Rubik', N'Toy/8.jpg', N'Toy/8.jpg', N'Toy/8.jpg', 120.00, 150.00, N'Khối Rubik xoay mượt trí tuệ.', N'Khối lập phương Rubik xoay trơn tru, màu sắc bền đẹp giúp rèn luyện tư duy logic và phản xạ. \n Không biết thì đừng mua, xoay mãi không giải được đâu', 4);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (9, N'Cây Xương Rồng', N'Toy/9.jpg', N'Toy/9.jpg', N'Toy/9.jpg', 210.00, 260.00, N'Cây xương rồng đồ chơi ngộ nghĩnh.', N'Cây xương rồng đồ chơi tạo hình đáng yêu, thích hợp trang trí bàn học và làm quà tặng. \n Cực kì láo, bạn nói gì nó cãi nấy', 3);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (10, N'Mô Hình Anya Mimikyu', N'Toy/mh-anya-mimikyu.jpg', NULL, NULL, 420.00, 490.00, N'Mô hình Anya Forger hóa trang Mimikyu kèm đế trưng bày.', N'Mô hình nhân vật Anya Forger mặc trang phục Mimikyu dễ thương, chi tiết sắc nét, chất liệu nhựa PVC cao cấp kèm đế trưng bày bàn học.', 1);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (11, N'Mô Hình Frieren Thảo Nguyên Hoa', N'Toy/mh-frieren-thao-nguyen.jpg', NULL, NULL, 550.00, 630.00, N'Mô hình Frieren cầm trượng đứng trên thảm hoa tinh xảo.', N'Mô hình Anime Frieren tạo dáng cùng quyền trượng trên đế thảm hoa nhiều màu sắc, phù hợp sưu tầm và trang trí góc làm việc.', 1);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (12, N'Mô Hình Frieren Máy Gắp Thú', N'Toy/mh-frieren-may-gap-thu.jpg', NULL, NULL, 390.00, 450.00, N'Mô hình Banpresto Frieren phong cách máy gắp thú mini.', N'Mô hình Frieren phiên bản máy gắp thú mini màu xanh pastel độc đáo từ Banpresto, kiểu dáng chibi ngộ nghĩnh.', 1);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (13, N'Mô Hình Frieren Rương Báu Mimic', N'Toy/mh-frieren-ruong-mimic.jpg', NULL, NULL, 360.00, 420.00, N'Mô hình Frieren bị rương Mimic kẹp đầu hài hước.', N'Tái hiện khoảnh khắc biểu tượng Frieren mở rương báu Mimic vui nhộn, hoàn thiện tỉ mỉ từng đường nét.', 1);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (14, N'Mô Hình Snow Miku Pha Lê', N'Toy/mh-snow-miku-pha-le.jpg', NULL, NULL, 680.00, 760.00, N'Mô hình Hatsune Miku Tuyết kèm thỏ Yukine và đế pha lê.', N'Mô hình Snow Miku phiên bản pha lê tuyết lấp lánh, tà khăn bay mềm mại đi kèm bé thỏ Yukine và đế lục giác trong suốt.', 1);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (15, N'Mô Hình Snow Miku Tiệm Bánh', N'Toy/mh-snow-miku-banh-ngot.jpg', NULL, NULL, 640.00, 720.00, N'Mô hình Snow Miku 2026 chủ đề bánh ngọt kèm hộp.', N'Mô hình Hatsune Miku Snow 2026 chủ đề tiệm bánh ngọt dễ thương, phối màu xanh trắng kèm hộp trưng bày chính hãng.', 1);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (16, N'Mô Hình Funko Pop Spider-Man', N'Toy/mh-funko-spiderman-1.jpg', N'Toy/mh-funko-spiderman-2.jpg', N'Toy/mh-funko-spiderman-3.jpg', 350.00, 420.00, N'Mô hình Funko Pop Marvel Spider-Man hộp trưng bày.', N'Mô hình Funko Pop Spider-Man với các phiên bản Classic #1422, Integrated Suit #913 và Deluxe TargetCon #1462 dành cho fan Marvel.', 1);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (17, N'Mô Hình Hatsune Miku Tai Mèo', N'Toy/mh-miku-tai-meo.jpg', NULL, NULL, 480.00, 550.00, N'Mô hình Hatsune Miku tai mèo đeo túi cực đáng yêu.', N'Mô hình Hatsune Miku tạo dáng tai mèo tinh nghịch kèm túi đeo tạo hình dễ thương và đế tròn trong suốt.', 1);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (18, N'Mô Hình Furina Genshin Impact', N'Toy/mh-furina-genshin.jpg', NULL, NULL, 590.00, 680.00, N'Mô hình Furina ôm tinh linh nước phiên bản sắc nét.', N'Mô hình nhân vật Furina trong Genshin Impact với trang phục xanh hoàng gia tinh xảo và biểu cảm rạng rỡ.', 1);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (19, N'LEGO Minecraft Ngôi Làng 21128', N'Toy/lr-lego-minecraft-ngoi-lang.jpg', NULL, NULL, 850.00, 960.00, N'Bộ lắp ráp LEGO Minecraft 1600 chi tiết kèm nhiều nhân vật.', N'Bộ lắp ráp LEGO Minecraft 21128 The Village gồm 1600 mảnh ghép nhựa ABS an toàn cùng Steve, Alex, Dân làng, Creeper và Iron Golem.', 6);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (20, N'Bộ Lắp Ráp Nhà Gỗ Mini 4 Mùa', N'Toy/lr-nha-go-mini-4-mua.jpg', NULL, NULL, 240.00, 290.00, N'Bộ xếp hình mini nhà gỗ Xuân Hạ Thu Đông nhựa ABS.', N'Bộ gạch lắp ráp tiểu cảnh nhà gỗ 4 mùa giúp thư giãn, rèn luyện sự khéo léo và trang trí góc bàn làm việc cực đẹp.', 6);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (21, N'Mô Hình Lắp Ráp Vali DIY', N'Toy/lr-vali-phong-ngu-diy.jpg', NULL, NULL, 310.00, 370.00, N'Mô hình tự lắp ghép phòng ngủ thu nhỏ trong vali có đèn.', N'Bộ lắp ráp nhà búp bê thu nhỏ đặt gọn trong vali cổ điển kèm đèn LED ấm áp, thích hợp làm quà tặng sáng tạo.', 6);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (22, N'Hộp Mù Sanrio Mystery Pastel', N'Toy/bl-sanrio-pastel.jpg', NULL, NULL, 150.00, 190.00, N'Hộp mù nhân vật Sanrio ngẫu nhiên tông pastel ngọt ngào.', N'Trải nghiệm mở hộp mù bất ngờ với các nhân vật Sanrio đáng yêu như Cinnamoroll, Hello Kitty, Kuromi phiên bản hộp pastel.', 7);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (23, N'Hộp Mù Pop Mart Little Ruby', N'Toy/bl-popmart-little-ruby.jpg', NULL, NULL, 260.00, 310.00, N'Blind Box Pop Mart x Little Ruby Cô Bé Quàng Khăn Đỏ.', N'Hộp mù sưu tầm Pop Mart x Little Ruby Series 01 lấy cảm hứng từ truyện cổ tích Cô Bé Quàng Khăn Đỏ độc đáo.', 7);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (24, N'Hộp Mù Hirono Rooted In Memory', N'Toy/bl-hirono-memory.jpg', NULL, NULL, 280.00, 330.00, N'Hộp mù Pop Mart Hirono nam châm kẹp trang trí.', N'Bộ sưu tập hộp mù Pop Mart Hirono Rooted In Memory thiết kế nam châm gắn tủ lạnh hoặc góc học tập đầy nghệ thuật.', 7);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (25, N'Hộp Mù Móc Khóa Pokemon', N'Toy/bl-pokemon-moc-khoa.jpg', NULL, NULL, 95.00, 125.00, N'Hộp mù móc khóa nhân vật Pokemon Pikachu và Eevee.', N'Hộp mù mini chứa ngẫu nhiên 1 móc khóa nhân vật Pokemon xinh xắn, phù hợp treo balo hoặc chìa khóa.', 7);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (26, N'Hộp Mù Gấu Bông Poképeace', N'Toy/bl-pokepeace-thu-bong.jpg', NULL, NULL, 220.00, 270.00, N'Blind Box thú nhồi bông Pokemon Poképeace mềm mịn.', N'Hộp mù thú nhồi bông chính hãng dòng Poképeace gồm Pikachu, Piplup, Scorbunny, Pichu nhỏ gọn mềm mại.', 7);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (27, N'Hộp Mù Blokees Pokemon', N'Toy/bl-blokees-pokemon.jpg', NULL, NULL, 190.00, 240.00, N'Hộp mù mô hình Pokemon có khớp: Snorlax, Lucario, Scizor.', N'Blind Box Blokees Pokemon phiên bản lắp khớp linh hoạt với hiệu ứng chiêu thức đẹp mắt.', 7);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (28, N'Hộp Mù Thỏ Đen Rattew 2267', N'Toy/bl-rattew-2267.jpg', NULL, NULL, 250.00, 295.00, N'Blind Box Art Toy thỏ đen Rattew phong cách bí ẩn.', N'Hộp mù mô hình Art Toy Rattew The Mystery với thiết kế chú thỏ đen cá tính cùng phiên bản hiếm Secret.', 7);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (29, N'Hộp Mù Missy Polysee Lolita', N'Toy/bl-missy-lolita.jpg', NULL, NULL, 230.00, 280.00, N'Hộp mù nhân vật Missy phong cách Sweet Lolita sưu tầm.', N'Blind Box Missy Polysee thiết kế dễ thương pha chút ma mị với nhiều tạo hình váy Lolita tinh xảo.', 7);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (30, N'Hộp Mù Genshin Impact Gathering', N'Toy/bl-genshin-gathering-1.jpg', N'Toy/bl-genshin-gathering-2.jpg', NULL, 320.00, 380.00, N'Blind Box Pop Mart x miHoYo Genshin Impact kèm thẻ.', N'Hộp mù Genshin Impact Gathering chính hãng Pop Mart x miHoYo, mở hộp nhận ngay mô hình kèm đế và card nhân vật.', 7);
INSERT INTO [dbo].[Product] ([ProId], [ProName], [ProImage], [ProImage2], [ProImage3], [ProPrice], [ProOldPrice], [ProShortDescription], [ProLongDescription], [CatId]) VALUES (31, N'Hộp Mù Minecraft Mini-Figure', N'Toy/bl-minecraft-mini-1.jpg', N'Toy/bl-minecraft-mini-2.jpg', N'Toy/bl-minecraft-mini-3.jpg', 135.00, 170.00, N'Hộp mù nhân vật Minecraft Mini-Figure nhiều series.', N'Hộp mù Minecraft Mini-Figure ngẫu nhiên thuộc các series Grass, Mine và Aquatic dành cho người hâm mộ Minecraft.', 7);
SET IDENTITY_INSERT [dbo].[Product] OFF;
GO

SET IDENTITY_INSERT [dbo].[RoleMaster] ON;
INSERT INTO [dbo].[RoleMaster] ([ID], [RoleName]) VALUES (1, 'Admin');
INSERT INTO [dbo].[RoleMaster] ([ID], [RoleName]) VALUES (2, 'User');
INSERT INTO [dbo].[RoleMaster] ([ID], [RoleName]) VALUES (3, 'Customer');
SET IDENTITY_INSERT [dbo].[RoleMaster] OFF;
GO

SET IDENTITY_INSERT [dbo].[Users] ON;
INSERT INTO [dbo].[Users] ([ID], [UserName], [UserPassword], [FullName], [Email]) VALUES (1, 'Admin', 'admin', N'Quản trị viên', 'admin@webapptoy.com');
INSERT INTO [dbo].[Users] ([ID], [UserName], [UserPassword], [FullName], [Email]) VALUES (2, 'User', 'user', N'Nhân viên', 'staff@webapptoy.com');
INSERT INTO [dbo].[Users] ([ID], [UserName], [UserPassword], [FullName], [Email]) VALUES (3, 'Customer', 'customer', N'Khách hàng', 'customer@gmail.com');
SET IDENTITY_INSERT [dbo].[Users] OFF;
GO

SET IDENTITY_INSERT [dbo].[UserRolesMapping] ON;
INSERT INTO [dbo].[UserRolesMapping] ([ID], [UserID], [RoleID]) VALUES (1, 1, 1);
INSERT INTO [dbo].[UserRolesMapping] ([ID], [UserID], [RoleID]) VALUES (2, 1, 2);
INSERT INTO [dbo].[UserRolesMapping] ([ID], [UserID], [RoleID]) VALUES (3, 1, 3);
INSERT INTO [dbo].[UserRolesMapping] ([ID], [UserID], [RoleID]) VALUES (4, 2, 2);
INSERT INTO [dbo].[UserRolesMapping] ([ID], [UserID], [RoleID]) VALUES (5, 3, 3);
SET IDENTITY_INSERT [dbo].[UserRolesMapping] OFF;
GO

