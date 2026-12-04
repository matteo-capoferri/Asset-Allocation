function D = load_asset_data(dataFile, sheetName, estStart, estEnd)
% LOAD_ASSET_DATA
% Read daily asset prices from Excel and compute simple returns.
%
% Expected Excel structure:
%   Date | Asset1 | Asset2 | ... | AssetN
%
% Example:
%   D = load_asset_data('data\asset_prices.xlsx','Prices');
%
% Optional estimation window:
%   D = load_asset_data('data\asset_prices.xlsx','Prices', ...
%                       datetime(2015,1,1),datetime(2022,12,31));


%% 0. Optional inputs

if nargin < 2 || isempty(sheetName)
    sheetName = 'Prices';
end

if nargin < 3
    estStart = [];
end

if nargin < 4
    estEnd = [];
end


%% 1. Read prices from Excel

TBL = readtable(dataFile,'Sheet',sheetName);

% First column = dates
rawDates = TBL{:,1};

% Remaining columns = asset prices
assetNames = TBL.Properties.VariableNames(2:end);
prices = TBL{:,2:end};


%% 2. Convert dates to datetime

if isdatetime(rawDates)

    dates = rawDates;

elseif isnumeric(rawDates)

    dates = datetime(rawDates,'ConvertFrom','excel');

else

    dates = datetime(rawDates);

end

dates = dates(:);


%% 3. Remove rows with missing prices

validRows = all(isfinite(prices),2);

if any(~validRows)
    fprintf('Removing %d rows with missing/non-finite prices.\n', ...
        sum(~validRows));
end

dates = dates(validRows);
prices = prices(validRows,:);


%% 4. Sort dates chronologically

[dates,order] = sort(dates);
prices = prices(order,:);


%% 5. Basic checks

if any(isnat(dates))
    error('The date column contains missing or unreadable dates.');
end

if numel(unique(dates)) ~= numel(dates)
    error('Duplicate dates found in the dataset.');
end

if any(prices(:) <= 0)
    error('Prices must be strictly positive.');
end


%% 6. Compute daily simple returns

% Return associated with dates(t) is:
% Price(t) / Price(t-1) - 1

allRet = prices(2:end,:) ./ prices(1:end-1,:) - 1;
allRetDates = dates(2:end);


%% 7. Select estimation window, if requested

inSample = true(size(allRetDates));

if ~isempty(estStart)
    inSample = inSample & allRetDates >= estStart;
end

if ~isempty(estEnd)
    inSample = inSample & allRetDates <= estEnd;
end

R = allRet(inSample,:);
retDates = allRetDates(inSample);


%% 8. Final checks

if isempty(R)
    error('No observations remain in the selected estimation period.');
end

if any(~isfinite(R(:)))
    error('The return matrix contains non-finite values.');
end

if any(std(R,0,1) <= 0)
    error('At least one asset has zero sample volatility.');
end


%% 9. Store outputs

D.R = R;
D.retDates = retDates;

D.names = assetNames;

D.prices = prices;
D.priceDates = dates;

D.allRet = allRet;
D.allRetDates = allRetDates;

D.T = size(R,1);
D.N = size(R,2);


%% 10. Print summary

fprintf('\nDataset: %s\n',dataFile);

fprintf('Returns: %s to %s | T = %d, N = %d\n', ...
    datestr(retDates(1),'yyyy-mm-dd'), ...
    datestr(retDates(end),'yyyy-mm-dd'), ...
    D.T,D.N);

fprintf('Assets: %s\n',strjoin(assetNames,', '));

end