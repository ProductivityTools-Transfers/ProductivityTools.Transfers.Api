IF COL_LENGTH('dbo.TransferHistory', 'TargetTag') IS NULL
BEGIN
    ALTER TABLE [dbo].[TransferHistory] ADD TargetTag VARCHAR(300)
END
GO

UPDATE th
SET th.TargetTag = tr.TargetTag
FROM [dbo].[TransferHistory] th
INNER JOIN [dbo].[Account] s ON s.Name = th.Source
INNER JOIN [dbo].[Account] t ON t.Name = th.Target
INNER JOIN [dbo].[Transfer] tr ON tr.SourceId = s.AccountId AND tr.TargetId = t.AccountId
WHERE th.TargetTag IS NULL AND tr.TargetTag IS NOT NULL
GO

CREATE OR ALTER VIEW [dbo].[TransferHistorySnapshot]
AS
SELECT Convert(date, getdate()) as Date
      ,s.Name as Source
      ,t.Name as Target
      ,tr.[Value]
      ,tr.[ValueComment]
      ,tr.[TargetTag]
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
INSERT INTO [dbo].[TransferHistory] (Date,Source,Target,Value,ValueComment,TargetTag)
SELECT Date,Source,Target,Value,ValueComment,TargetTag FROM dbo.TransferHistorySnapshot
GO
