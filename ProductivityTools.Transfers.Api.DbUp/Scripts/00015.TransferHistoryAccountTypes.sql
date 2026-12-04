IF COL_LENGTH('dbo.TransferHistory', 'SourceType') IS NULL
BEGIN
    ALTER TABLE [dbo].[TransferHistory] ADD SourceType VARCHAR(50)
END
GO

IF COL_LENGTH('dbo.TransferHistory', 'TargetType') IS NULL
BEGIN
    ALTER TABLE [dbo].[TransferHistory] ADD TargetType VARCHAR(50)
END
GO

UPDATE th
SET th.SourceType = s.[Type]
FROM [dbo].[TransferHistory] th
INNER JOIN [dbo].[Account] s ON s.Name = th.Source
WHERE th.SourceType IS NULL AND s.[Type] IS NOT NULL
GO

UPDATE th
SET th.TargetType = t.[Type]
FROM [dbo].[TransferHistory] th
INNER JOIN [dbo].[Account] t ON t.Name = th.Target
WHERE th.TargetType IS NULL AND t.[Type] IS NOT NULL
GO

CREATE OR ALTER VIEW [dbo].[TransferHistorySnapshot]
AS
SELECT Convert(date, getdate()) as Date
      ,s.Name as Source
      ,t.Name as Target
      ,tr.[Value]
      ,tr.[ValueComment]
      ,tr.[TargetTag]
      ,s.[Type] as SourceType
      ,t.[Type] as TargetType
  FROM [dbo].[Transfer] tr
  join dbo.Account s on s.AccountId=tr.SourceId
  join dbo.Account t on t.AccountId=tr.TargetId
GO

CREATE OR ALTER PROCEDURE [dbo].[TodayTransferHistory]
AS
DECLARE @Today DATE
SELECT top 1 @Today=[Date] FROM [dbo].[TransferHistorySnapshot]
SELECT @Today

DELETE [dbo].[TransferHistory] WHERE Date=@Today
INSERT INTO [dbo].[TransferHistory] (Date,Source,Target,Value,ValueComment,TargetTag,SourceType,TargetType)
SELECT Date,Source,Target,Value,ValueComment,TargetTag,SourceType,TargetType FROM dbo.TransferHistorySnapshot
GO
