classdef BidsItem
	properties (GetAccess = public, SetAccess = public)
		rawDataset(1,1)			string {mustBeFolder} = pwd
		derivDataset(1,1)		string {mustBeFolder} = pwd
		subject(1,1)			string {mustBeNonzeroLengthText} = "subject"
		session(1,1)			string {mustBeOptionalText} = string(missing)
		scanType(1,1)			ni.database.ScanType {mustBeValidScanType} = ni.database.ScanType.Anat
		task(1,1)				string {mustBeOptionalText} = string(missing)
		acquisition(1,1)		string {mustBeOptionalText} = string(missing)
		contrastAgent(1,1)		string {mustBeOptionalText} = string(missing)
		direction(1,1)			string {mustBeOptionalText} = string(missing)
		reconstruction(1,1)		string {mustBeOptionalText} = string(missing)
		echo(1,1)				double {mustBeOptionalPositiveInteger} = NaN
		run(1,1)				double {mustBeOptionalPositiveInteger} = NaN
		space(1,1)				ni.types.DataSpace = ni.types.DataSpace.Unknown
		hemisphere(1,1)			ni.types.Hemisphere = ni.types.Hemisphere.Unknown
		resolution(1,1)			double {mustBeOptionalPositiveInteger} = NaN
		density(1,1)			ni.space.surface.MeshDensity = ni.space.surface.MeshDensity.Unknown
		label(1,1)				string {mustBeOptionalText} = string(missing)
		description(1,1)		string {mustBeOptionalText} = string(missing)
		suffix(1,1)				string {mustBeNonzeroLengthText} = "T1w"
		extension(1,1)			string {mustBeValidExtension} = "nii.gz"
	end
	
	properties (Access = private, Constant)
		dict = getDict
	end
	
	methods (Static)
		function this = scan (folder)
			arguments
				folder(:,1)		string {mustBeFolder}
			end
	
			this = ni.database.internal.BidsItem.extract(getFilesInDir(folder));
		end
		
		function this = extract (scan)
			arguments
				scan(:,1)		string
			end
	
			[type,f,e] = fileparts(scan);
			[p,type] = fileparts(type);
			
			tokens = regexp(f+e, ni.database.internal.BidsItem.dict.regexp, 'tokens', 'once', 'forcecelloutput');
			match  = ~cellfun(@isempty, tokens);
			tokens = cat(1, tokens{:});
			if isempty(tokens)
				this = ni.database.internal.BidsItem.empty;
				return;
			end
			props = [ni.database.internal.BidsItem.dict.entity; "scanType"]';
			scan   = array2table( ...
				[extractAfter(tokens(:,1:end-2), "-"), tokens(:,end-1:end), type(match)], ...
				'VariableNames', props);
			
			scan.echo = double(scan.echo);
			scan.run  = double(scan.run);
			scan.hemisphere(ismissing(scan.hemisphere)) = "unknown";
			scan.resolution = double(scan.resolution);
			scan.space(ismissing(scan.space)) = "unknown";
			
			hasFslrDensity = endsWith(scan.density, "k");
			scan.density(hasFslrDensity) = "fsLR" + scan.density(hasFslrDensity);
			scan.density(scan.density == "fsLR91k") = "fsLR32k";	% Solve ambiguity in "density" BIDS spec
			scan.density(ismissing(scan.density)) = "Unknown";
			scan.scanType = ni.database.ScanType(scan.scanType);
			
			this(height(scan)) = ni.database.internal.BidsItem;
			scan = table2cell(scan);
			for i=1:length(props)
				[this.(props{i})] = scan{:,i};
			end
			
			p = p(match);
			[p,dnname] = fileparts(p);
			j = startsWith(dnname, "ses-");
			p(j) = fileparts(p(j));

			rp = fileparts(p);
			[rp,dname] = fileparts(rp);
			j = dname ~= "derivatives";
			rp(j) = p(j); 

			p = cellstr(p);
			rp = cellstr(rp);
			[this.derivDataset] = p{:};
			[this.rawDataset] = rp{:};
		end
	end
	
	methods
		function this = BidsItem (arg)
			arguments
				arg.?ni.database.internal.BidsItem
			end
			
			fn = fieldnames(arg);
			for i=1:length(fn)
				this.(fn{i}) = arg.(fn{i});
			end
		end
		
		function this = set (this, prop, value)
			arguments
				this(1,:)	ni.database.internal.BidsItem
			end
			
			arguments (Repeating)
				prop(1,1)	string {mustBeValidProp(this, prop)}
				value(1,1)
			end
			
			if ~isempty(this)
				for i=1:length(prop)
					[this.(prop{i})] = deal(value{i});
				end
			end
		end
		
		function this = base (this)
			if ~isempty(this)
				[this.space]		= deal(ni.types.DataSpace.Unknown);
				[this.label]		= deal(string(missing));
				[this.hemisphere]	= deal(ni.types.Hemisphere.Unknown);
				[this.resolution]	= deal(NaN);
				[this.density]		= deal(ni.space.surface.MeshDensity.Unknown);
				[this.description]	= deal(string(missing));
			end
		end
		
		function this = original (this)
			this = base(this);
			if ~isempty(this)
				[this.derivDataset] = deal(this.rawDataset);
			end
		end
		
		function [f,j] = fullName (this)
			p = folder(this);
			[f,j] = fileName(this);
			j = fullfile([this.derivDataset], p, j);
			f = fullfile([this.derivDataset], p, f);
		end
		
		function p = folder (this)
			p = "sub-" + [this.subject];
			
			ex = ~ismissing([this.session]);
			p(ex) = p(ex) + filesep + "ses-" + [this(ex).session];
			p = p + filesep + lower(string([this.scanType]));
		end
		
		function [f,j] = fileName (this)
			f = scanName(this) + "_" + [this.suffix];
			j = f + ".json";
			f = f + "." + [this.extension];
		end
		
		function f = scanName (this)
			f = "sub-" + [this.subject];
			
			ex = ~ismissing([this.session]);
			f(ex) = f(ex) + "_ses-" + [this(ex).session];
			
			ex = ~ismissing([this.task]);
			f(ex) = f(ex) + "_task-" + [this(ex).task];
			
			ex = ~ismissing([this.acquisition]);
			f(ex) = f(ex) + "_acq-" + [this(ex).acquisition];
			
			ex = ~ismissing([this.contrastAgent]);
			f(ex) = f(ex) + "_ce-" + [this(ex).contrastAgent];
			
			ex = ~ismissing([this.direction]);
			f(ex) = f(ex) + "_dir-" + [this(ex).direction];
			
			ex = ~ismissing([this.reconstruction]);
			f(ex) = f(ex) + "_rec-" + [this(ex).reconstruction];
			
			ex = ~isnan([this.echo]);
			f(ex) = f(ex) + "_echo-" + [this(ex).echo];
			
			ex = ~isnan([this.run]);
			f(ex) = f(ex) + "_run-" + [this(ex).run];
			
			ex = [this.space] ~= ni.types.DataSpace.Unknown;
			f(ex) = f(ex) + "_space-" + string([this(ex).space]);
			
			ex = [this.hemisphere] == ni.types.Hemisphere.L;
			f(ex) = f(ex) + "_hemi-L";
			
			ex = [this.hemisphere] == ni.types.Hemisphere.R;
			f(ex) = f(ex) + "_hemi-R";
			
			ex = ~isnan([this.resolution]);
			f(ex) = f(ex) + "_res-" + [this(ex).resolution];
			
			ex = [this.density] == ni.space.surface.MeshDensity.fsLR164k;
			f(ex) = f(ex) + "_den-164k";
			
			ex = [this.density] == ni.space.surface.MeshDensity.fsLR74k;
			f(ex) = f(ex) + "_den-74k";
			
			ex = [this.density] == ni.space.surface.MeshDensity.fsLR59k;
			f(ex) = f(ex) + "_den-59k";
			
			ex = [this.density] == ni.space.surface.MeshDensity.fsLR32k & [this.extension] == "dtseries.nii";
			f(ex) = f(ex) + "_den-91k";
			
			ex = [this.density] == ni.space.surface.MeshDensity.fsLR32k & [this.extension] ~= "dtseries.nii";
			f(ex) = f(ex) + "_den-32k";
			
			ex = ~ismissing([this.label]);
			f(ex) = f(ex) + "_label-" + [this(ex).label];
			
			ex = ~ismissing([this.description]);
			f(ex) = f(ex) + "_desc-" + [this(ex).description];
		end
		
		function T = table (this)
			T = table([this.subject]', [this.session]', [this.scanType]', ...
				[this.task]', [this.acquisition]', ...
				[this.contrastAgent]', [this.direction]', [this.reconstruction]', ...
				[this.echo]', [this.run]', [this.space]', [this.label]', ...
				[this.hemisphere]', [this.resolution]', [this.density]', ...
				[this.description]', [this.suffix]', [this.extension]', ...
				'VariableNames', ["Subject","Session","ScanType", ...
				"Task","Acquisition", ...
				"ContrastAgent","Direction","Reconstruction", ...
				"Echo","Run","Space","Label", ...
				"Hemisphere","Resolution","Density", ...
				"Description","Suffix","Extension"]);
		end
		
		function disp (this)
			if numel(this) > 1
				disp(table(this));
			else
				builtin('disp', this);
			end
		end
	end
	
	methods (Access = private)
		function mustBeValidProp (this, prop)
			mustBeMember(prop, properties(this));
		end
	end
end

function dict = getDict
	dict.regexp = [ ...
		"session",			"ses",  "[a-zA-Z0-9]+"
		"task",				"task", "[a-zA-Z0-9]+"
		"acquisition",		"acq",	"[a-zA-Z0-9]+"
		"contrastAgent",	"ce",	"[a-zA-Z0-9]+"
		"direction",		"dir",	"[a-zA-Z0-9]+"
		"reconstruction",	"rec",	"[a-zA-Z0-9]+"
		"echo",				"echo", "[0-9]+"
		"run",				"run",	"[0-9]+"
		"space",			"space","[a-zA-Z0-9]+"
		"hemisphere",		"hemi",	"(L|R)"
		"resolution",		"res",	"[0-9]"
		"density",			"den",	"[a-zA-Z0-9]+"
		"label",			"label","[a-zA-Z0-9]+"
		"description",		"desc", "[a-zA-Z0-9]+"
		];
	dict.entity = ["subject"; dict.regexp(:,1); "suffix"; "extension"];
	dict.extension = ["nii.gz","nii","dtseries.nii","dtseries.json","surf.gii","shape.gii","label.gii","json","tsv","csv","txt"];
	dict.regexp = "(_" + dict.regexp(:,2) + "-" + dict.regexp(:,3) + ")?";
	dict.regexp = "^(sub-[a-zA-Z0-9]+)?" + join(dict.regexp, "") + ...
		"_([a-zA-Z0-9]+)\." + ...
		"(" + join(replace(dict.extension, ".", "\."), "|") + ")$";
end

function f = getFilesInDir (d)
	d = dir(d);
	f = fullfile({d.folder}, {d.name});
	F = f([d.isdir] & ~startsWith({d.name}, '.'));
	f = f(~[d.isdir]);
	for i=1:length(F)
		f = [f, getFilesInDir(F{i})]; %#ok<AGROW>
	end
end

function mustBeOptionalPositiveInteger (val)
	if ~isnan(val)
		mustBeInteger(val);
		mustBePositive(val);
	end
end

function mustBeOptionalText (str)
	if ~ismissing(str)
		mustBeNonzeroLengthText(str);
	end
end

function mustBeValidScanType (type)
	assert(type ~= ni.database.ScanType.Unknown, 'Invalid scan type.');
end

function mustBeValidExtension (ext)
	mustBeMember(ext, ni.database.internal.BidsItem.dict.extension);
end

