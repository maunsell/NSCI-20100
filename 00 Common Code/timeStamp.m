function timeChar = timeStamp()
% timeStamp  Timestamp used in saved data and plot file names, e.g. '26-Dec-20-144535'.
% Defined here only, so plots and the data they came from always share a format.
% The year is included because lab computers can keep files from earlier years.

timeChar = char(datetime('now', 'Format', 'yy-MMM-dd-HHmmss'));
end
