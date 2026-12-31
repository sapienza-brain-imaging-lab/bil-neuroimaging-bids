classdef (Abstract) BidsDataset < ni.database.Database
	properties (GetAccess = public, SetAccess = private)
		version(1,1)		string
		folder(1,1)			string
	end

	properties (GetAccess = public, SetAccess = protected)
		isDerivative(1,1)	logical
	end

	properties (GetAccess = protected, SetAccess = private, Dependent)
		scanTable
		sessionTable
		subjectTable
		groupTable
		taskTable
		regionTable
	end

	properties (Access = private, Transient)
		prSubjects
		prSessions
		prScans
		prTasks
		cache
	end

	properties (Access = private, Constant)
		motionConfounds = ["global_signal_derivative1"
			"global_signal_derivative1_power2"
			"csf_derivative1"
			"csf_derivative1_power2"
			"white_matter_derivative1"
			"white_matter_derivative1_power2"
			"std_dvars"
			"dvars"
			"framewise_displacement"
			"rmsd"
			"trans_x_derivative1"
			"trans_x_derivative1_power2"
			"trans_y_derivative1"
			"trans_y_derivative1_power2"
			"trans_z_derivative1"
			"trans_z_derivative1_power2"
			"rot_x_derivative1"
			"rot_x_derivative1_power2"
			"rot_y_derivative1"
			"rot_y_derivative1_power2"
			"rot_z_derivative1"
			"rot_z_derivative1_power2"]
	end

	properties (Access = private, Constant)
		indexVersion	= 2		% Change it when the content of the index changes
	end

	methods (Access = public)
		function this = BidsDataset (folder, arg)
			arguments
				folder(1,1)			string {mustBeFolder}
			end

			arguments
				arg.Create(1,1)		logical = false
			end

			this.folder = io.abspath(folder);
			try
				[this.name, this.version] = validateBidsDataset(this);
			catch err
				if arg.Create
					[this.name, this.version] = createBidsDataset(this);
				else
					rethrow(err);
				end
			end
		end

		function reindex (this)
			for i=1:numel(this)
				bidsCacheFile = fullfile(this(i).folder, "bids.mat");
				if isfile(bidsCacheFile)
					delete(bidsCacheFile);
				end
				flushDatabase(this(i));
			end
		end
	end

	methods (Access = protected)
		function flushDatabase (this)
			this.prSubjects = [];
			this.prSessions = [];
			this.prScans = [];
			this.prTasks = [];
			this.cache = {};
		end

		function flag = scansExist (this, id)
			flag = ismember(id, this.scanTable.id);
		end

		function id = queryScans (this, q)
			scan = q.run(this.scanTable);
			id = scan.id;
		end

		function item = queryItems (this, q)
			[~, found] = q.run(this.scanTable);
			for i=find(found')
				getDbItem(this, i);
			end
			item = [this.cache{found}];
		end

		function found = filterScans (this, id, q)
			[ex,j] = ismember(id, this.scanTable.id);
			found = false(size(id));
			found(ex) = q.run(this.scanTable(j(ex),:));
		end

		function record = fetchScans (this, id)
			record = cell(size(id));
			[ex,j] = ismember(id, this.scanTable.id);
			record(ex) = num2cell(table2struct(this.scanTable(j(ex),:)));
		end

		function flag = sessionsExist (this, id)
			flag = ismember(id, this.sessionTable.id);
		end

		function id = querySessions (this, q)
			session = q.run(this.sessionTable);
			if isempty(session)
				id = string.empty;
			else
				id = session.id;
			end
		end

		function found = filterSessions (this, id, q)
			[ex,j] = ismember(id, this.sessionTable.id);
			found = false(size(id));
			found(ex) = q.run(this.sessionTable(j(ex),:));
		end

		function record = fetchSessions (this, id)
			record = cell(size(id));
			[ex,j] = ismember(id, this.sessionTable.id);
			record(ex) = num2cell(table2struct(this.sessionTable(j(ex),:)));
		end

		function flag = subjectsExist (this, id)
			flag = ismember(id, this.subjectTable.id);
		end

		function id = querySubjects (this, q)
			subject = q.run(this.subjectTable);
			id = subject.id;
		end

		function found = filterSubjects (this, id, q)
			[ex,j] = ismember(id, this.subjectTable.id);
			found = false(size(id));
			found(ex) = q.run(this.subjectTable(j(ex),:));
		end

		function record = fetchSubjects (this, id)
			record = cell(size(id));
			[ex,j] = ismember(id, this.subjectTable.id);
			record(ex) = num2cell(table2struct(this.subjectTable(j(ex),:)));
		end

		function flag = groupsExist (this, id)
			flag = ismember(id, this.groupTable.id);
		end

		function id = queryGroups (this, q)
			group = q.run(this.groupTable);
			id = group.id;
		end

		function found = filterGroups (this, id, q)
			[ex,j] = ismember(id, this.groupTable.id);
			found = false(size(id));
			found(ex) = q.run(this.groupTable(j(ex),:));
		end

		function record = fetchGroups (this, id)
			record = cell(size(id));
			[ex,j] = ismember(id, this.groupTable.id);
			record(ex) = num2cell(table2struct(this.groupTable(j(ex),:)));
		end

		function flag = tasksExist (this, id)
			flag = ismember(id, this.taskTable.id);
		end

		function id = queryTasks (this, q)
			task = q.run(this.taskTable);
			id = task.id;
		end

		function found = filterTasks (this, id, q)
			[ex,j] = ismember(id, this.taskTable.id);
			found = false(size(id));
			found(ex) = q.run(this.taskTable(j(ex),:));
		end

		function record = fetchTasks (this, id)
			record = cell(size(id));
			[ex,j] = ismember(id, this.taskTable.id);
			record(ex) = num2cell(table2struct(this.taskTable(j(ex),:)));
		end

		function flag = regionsExist (this, id)
			flag = ismember(id, this.regionTable.id);
		end

		function id = queryRegions (this, q)
			region = q.run(this.regionTable);
			id = region.id;
		end

		function found = filterRegions (this, id, q)
			[ex,j] = ismember(id, this.regionTable.id);
			found = false(size(id));
			found(ex) = q.run(this.regionTable(j(ex),:));
		end

		function record = fetchRegions (this, id)
			record = cell(size(id));
			[ex,j] = ismember(id, this.regionTable.id);
			record(ex) = num2cell(table2struct(this.regionTable(j(ex),:)));
		end

		function item = findItems (this, volumeQuery, surfaceQuery)
			item = [queryScans(this, volumeQuery); queryScans(this, surfaceQuery)];
		end

		function [scan, ex] = findScans (this, id)
			[ex, j] = ismember(id, this.scanTable.id);
			scan = this.scanTable(j(ex),:);
		end

		function meta = getScanMetadata (this, id)
			fileName	= getScanFileName(this, id, "metadata");
			valid		= ~ismissing(fileName);
			meta		= repmat({struct}, size(id));
			meta(valid) = arrayfun(@io.jsondecode, fileName(valid), 'UniformOutput', false);
		end

		function protocols = getScanProtocol (this, id)
			events		= getScanFileName(this, id, "events");
			regressors	= getScanFileName(this, id, "regressors");
			confounds	= getScanFileName(this, id, "confounds");
			aroma		= getScanFileName(this, id, "aroma");
			protocols	= repmat(ni.glm.fmri.Protocol, size(id));
			for i=1:length(id)
				protocols(i).name = id(i);
				if ~ismissing(events(i))
					protocols(i).trialTable = events(i);
				end
				if ~ismissing(regressors(i))
					protocols(i).regressor.table = regressors(i);
				end
				if ~ismissing(confounds(i))
					protocols(i).confound.table = confounds(i);
					j = startsWith(protocols(i).confound.name, "aroma_motion_");
					protocols(i).confound.name(j) = "ica_noise_" + (1:sum(j));
					k = isnan(protocols(i).confound.value(1,:)) & ismember(protocols(i).confound.name, this.motionConfounds);
					if any(k)
						protocols(i).confound.value(1,k) = 0;
					end
				end
				if ~ismissing(aroma(i,1))
					if ~ismissing(confounds(i))
						protocols(i).confound.table(:,j) = [];
					end
					signal = table2array(readtable(aroma(i,1), 'FileType', 'text', 'Delimiter', '\t', 'NumHeaderLines', 0));
					noiseIdx = double(string(split(fileread(aroma(i,2)),",")));
					noise = signal(:,noiseIdx);
					signal(:,noiseIdx) = [];
					protocols(i).confound.table = [protocols(i).confound.table, ...
						array2table(signal, 'VariableNames', "ica_signal_" + (1:size(signal,2))), ...
						array2table(noise, 'VariableNames', "ica_noise_" + (1:size(noise,2)))];
				end
			end
		end

		function f = getScanFileName (this, id, type)
			[scan, ex]	= findScans(this, id);
			filePath	= this.folder + "/" + scan.folder + "/" + lower(string(scan.scanType)) + "/";
			if ispc && ~isempty(scan)
				filePath = replace(filePath, "/", "\");
			end

			if nargin < 3
				type = "image";
			end

			switch type
				case "image"
					fileName = scan.id;
					withHemi = ~ismissing(scan.hemiPrefix);
					if any(withHemi)
						fileName(:,2) = string(missing);
						fileName(withHemi,:) = hemiFileNames(scan(withHemi,:));
					end
					fileName = fileName + "." + scan.extension;
				case {"rawmetadata", "metadata"}
					fileName = scan.id;
					withHemi = ~ismissing(scan.hemiPrefix);
					if any(withHemi)
						fileName(:,2) = string(missing);
						fileName(withHemi,:) = hemiFileNames(scan(withHemi,:));
					end
					e = scan.extension == "dtseries.nii";
					fileName( e,:) = fileName( e,:) + ".dtseries.json";
					fileName(~e,:) = fileName(~e,:) + ".json";
				case "events"
					fileName = extractBefore(scan.id, "_" + scan.suffix);
					fileName = fileName + "_events.tsv";
					fileName(scan.suffix ~= "bold") = string(missing);
				case "regressors"
					baseName = extractBefore(scan.id, "_" + scan.suffix);
					fileName = baseName + "_timeseries.tsv";
					e = isfile(filePath + fileName);
					fileName(~e) = baseName(~e) + "_regressors.tsv";
				case "confounds"
					baseName = getOriginal(this, scan, false);
					fileName = baseName + "_desc-confounds_timeseries.tsv";
					e = isfile(filePath + fileName);
					fileName(~e) = baseName(~e) + "_desc-confounds_regressors.tsv";
				case "aroma"
					baseName = getOriginal(this, scan, false);
					fileName = [baseName + "_desc-MELODIC_mixing.tsv", baseName + "_AROMAnoiseICs.csv"];
			end
			fileName = filePath + fileName;
			fileName(~isfile(fileName)) = string(missing);
			f = repmat(string(missing), [length(id), size(fileName,2)]);
			f(ex,:) = fileName;
		end

		function ref = getScanReference (this, id)
			[ex,j] = ismember(id, this.scanTable.id);
			j = j(ex);
			em = cellfun(@isempty, this.cache(j));
			for i=find(em)
				getDbItem(this, j(i));
			end
			ref = [this.cache{j}];
		end

		function ref = getSurfaceReference (this, id)
			ref = cell(size(id));
			[ex,j] = ismember(id, this.scanTable.id);
			for i=find(ex)
				ref{i} = getSurfaceRef(this, this.scanTable(j(i),:));
			end
		end

		function scan = getScanSubject (this, id)
			scan = cell(size(id));
			[ex,j] = ismember(id, this.scanTable.id);
			for i=find(ex)
				q = struct('subject', this.scanTable.subject(j(i)), 'suffix', "T1w");
				if this.scanTable.space(j(i)) == ni.types.DataSpace.fsLR
					q.space = ni.types.DataSpace.MNI152NLin6Asym;
				else
					q.space = this.scanTable.space(j(i));
				end
				scan{i} = this.scans(q);
				anat = get(scan{i}, "resolution");
				anat.resolution(isnan(anat.resolution)) = 100;
				[~,k] = min(anat.resolution);
				scan{i} = scan{i}(k);

				if this.scanTable.space(j(i)) == ni.types.DataSpace.fsLR
					q = struct('subject', this.scanTable.subject(j(i)));
					q.space = ni.types.DataSpace.fsLR;
					q.scanType = ni.database.ScanType.Anat;
					q.extension = "shape.gii";
					s1 = this.scans(q);
					q.extension = "dscalar.nii";
					s2 = this.scans(q);
					scan{i} = [scan{i}, s1, s2];
				end
			end
		end

		function name = getOriginal (~, scan, suffix)
			scan = getBaseScan(scan);
			name = scan2baseFileName(scan, suffix);
		end
	end

	methods
		function T = get.scanTable (this)
			if isempty(this.prScans)
				[this.prScans, this.prSessions] = getDatasetCachedTables(this);
				this.cache = cell(1, height(this.prScans));
			end
			T = this.prScans;
		end

		function T = get.sessionTable (this)
			if isempty(this.prSessions)
				[this.prScans, this.prSessions] = getDatasetCachedTables(this);
				this.cache = cell(1, height(this.prScans));
			end
			T = this.prSessions;
		end

		function T = get.subjectTable (this)
			if isempty(this.prSubjects)
				sca = this.scanTable;
				this.prSubjects = retrieveSubjectMetadata(this, unique([sca.subject]));
				if ~any(this.prSubjects.Properties.VariableNames == "group")
					this.prSubjects.group(:) = "default";
				end
				this.prSubjects.group(ismissing(this.prSubjects.group)) = "default";
			end
			T = this.prSubjects;
		end

		function T = get.groupTable (this)
			T = table(unique(this.subjectTable.group), 'VariableNames', "id");
		end

		function T = get.taskTable (this)
			if isempty(this.prTasks)
				id = unique(this.scanTable.task);
				id(ismissing(id)) = [];
				this.prTasks = table(id);
			end
			T = this.prTasks;
		end

		function T = get.regionTable (this)
			T = this.scanTable;
			T = T(ismember(T.suffix, ["mask","dseg","probseg"]),:);
			T.name = T.label;
			T.name(ismissing(T.name)) = T.description(ismissing(T.name));
			T(T.name == "",:) = [];
		end
	end

	methods (Access = private)
		function getDbItem (this, idx)
			scan = this.scanTable(idx,:);
			file = getScanFileName(this, scan.id, "image");

			switch scan.scanType
				case ni.database.ScanType.Anat
					switch scan.extension
						case "surf.gii"
							if scan.geometricType == ni.space.surface.GeometricType.Flat
								topologicalType = ni.space.surface.TopologicalType.Cut;
							else
								topologicalType = ni.space.surface.TopologicalType.Closed;
							end
							item = ni.reference.surface.SurfacePair(file(1), file(2), scan.id, ...
								'numNodes',			double(scan.density), ...
								'geometricType',	scan.geometricType, ...
								'topologicalType',	topologicalType);
						case "label.gii"
							item = getLabelItem(this, scan, file, false, true);
						case "shape.gii"
							item = ni.reference.dataset.Map(file, scan.id, ...
								'map',				scan.suffix, ...
								'hasVolumes',		false, ...
								'hasSurfaces',		true);
						case "dlabel.nii"
							item = getLabelItem(this, scan, file, true, true);
						case "dscalar.nii"
							item = ni.reference.dataset.Map(file, scan.id, ...
								'map',				getScanName(this, scan), ...
								'hasVolumes',		true, ...
								'hasSurfaces',		true);
						otherwise
							if any(scan.imageType{1} == ni.image.ImageType.Labels)
								item = getLabelItem(this, scan, file, true, false);
							else
								item = ni.reference.dataset.Map(file, scan.id, ...
									'map',				getScanName(this, scan), ...
									'hasVolumes',		true, ...
									'hasSurfaces',		false);
							end
					end
				case ni.database.ScanType.Func
					if scan.suffix == "bold"
						item = ni.reference.dataset.TimeSeries(file, scan.id, ...
							'hasVolumes',		true, ...
							'hasSurfaces',		scan.extension == "dtseries.nii", ...
							'protocol',			@()getScanProtocol(this, scan.id));
						item.startFrames = sum(startsWith(item.protocol.confound.name, "non_steady_state_outlier"));
						file = getScanFileName(this, scan.id, "rawmetadata");
						if ~ismissing(file)
							meta = io.jsondecode(file);
							if isfield(meta, 'RepetitionTime')
								item.repetitionTime = meta.RepetitionTime;
							end
							if isfield(meta, 'EchoTime')
								item.echoTime = meta.EchoTime;
							end
							if isfield(meta, 'SteadyStateVolumes')
								item.startFrames = meta.SteadyStateVolumes;
							end
						end
					else
						item = ni.reference.dataset.Map(file, scan.id, ...
							'map',				scan.suffix, ...
							'hasVolumes',		true, ...
							'hasSurfaces',		scan.extension == "dscalar.nii");
					end
				otherwise
					return
			end
			ref = getSurfaceRef(this, scan);
			if ~isempty(ref)
				addSurface(item, [ref.leftHemisphere, ref.rightHemisphere]);
				flush(item);
			end
			this.cache{idx} = item;
		end

		function name = getScanName (~, scan)
			if ~ismissing(scan.label)
				name = scan.label;
			elseif scan.description ~= ""
				name = scan.description;
			else
				name = scan.suffix;
			end
		end

		function item = getLabelItem (this, scan, file, hasVolumes, hasSurfaces)
			regionName = scan.label;
			if ismissing(regionName), regionName = scan.description; end
			labelFile = extractBefore(file, scan.extension) + "tsv";
			if ~isfile(labelFile)
				labelFile = fullfile(this.folder, "desc-" + regionName + "_dseg.tsv");
			end
			if isfile(labelFile)
				labels = ni.types.Label.load(labelFile);
			else
				labels = ni.types.Label.empty;
			end
			item = ni.reference.dataset.Label(file, scan.id, ...
				'map',				regionName, ...
				'label',			labels, ...
				'hasVolumes',		hasVolumes, ...
				'hasSurfaces',		hasSurfaces);
		end

		function ref = getSurfaceRef (this, scan)
			hasSurface = (endsWith(scan.extension, "gii") && scan.extension ~= "surf.gii") || any(scan.extension == ["dtseries.nii","dscalar.nii","dlabel.nii"]);
			if hasSurface
				if ismissing(scan.subject)
					sameSubject = ismissing(this.scanTable.subject);
				else
					sameSubject = this.scanTable.subject == scan.subject;
				end
				ref = this.scanTable.id(sameSubject & this.scanTable.extension == "surf.gii" & this.scanTable.density == scan.density);
				ref = getScanReference(this, ref);
			else
				ref = ni.reference.surface.SurfacePair.empty;
			end
		end

		function [name, version] = validateBidsDataset (this)
			desc = fullfile(this.folder, "dataset_description.json");
			if ~isfile(desc)
				error('Not a valid BIDS dataset.');
			end
			try
				json = io.jsondecode(desc);
			catch
				error('The folder "%s" does not contain a valid BIDS dataset.', this.folder);
			end
			if ~isstruct(json) || ~isscalar(json) || ...
					~isfield(json, 'Name') || (~ischar(json.Name) && ~isstring(json.Name)) || ...
					~isfield(json, 'BIDSVersion') || (~ischar(json.BIDSVersion) && ~isstring(json.BIDSVersion))
				error('Not a valid BIDS dataset.');
			end
			name = json.Name;
			version = json.BIDSVersion;
		end

		function [name, version] = createBidsDataset (this)
			[~, name] = fileparts(this.folder);
			version = "1.6.0";
			fid = fopen(fullfile(this.folder, "dataset_description.json"), 'w');
			fprintf(fid, '{\n  "Name": "%s",\n  "BIDSVersion": "%s"\n}\n', ...
				name, version);
			fclose(fid);
		end

		function [scan, session] = getDatasetCachedTables (this)
			cacheFile = fullfile(this.folder, "bids.mat");
			readCache = isfile(cacheFile);
			if readCache
				d = dir(cacheFile);
				d2 = dir(fullfile(this.folder, "dataset_description.json"));
				readCache = d2.datenum < d.datenum;
			end
			if readCache
				try %#ok<TRYNC>
					index = load(cacheFile);
					if index.indexVersion == this.indexVersion
						scan = index.scan;
						session = index.session;
						return
					end
				end
			end
			log.info('Reindexing BIDS dataset %s...', this.name);
			[scan, session] = reindexBidsDataset(this);
			indexVersion = this.indexVersion;
			save(cacheFile, 'scan', 'session', 'indexVersion', '-v7');
			log.info('Reindexing complete');
		end

		function [scanTable, sessionTable] = reindexBidsDataset (this)
			% Get list of subject directories
			sub = listSubjectDirectories(this, "sub-");

			% Get list of session directories and associate to session metadata
			ses = cell(2, size(sub,2));
			if isempty(sub)
				sessionTable = array2table(strings(0,3), VariableNames=["id","subject","session"]);
			else
				for i=1:size(ses,2)
					ses{1,i} = listSessionDirectories(this, "sub-", sub(:,i));
					ses{2,i} = retrieveSessionMetadata(this, sub(:,i), ses{1,i}(4,:));
				end
				sessionTable = io.tablecat(ses{2,:});
				ses = [ses{1,:}];
				[~, j] = ismember(sessionTable.id, ses(4,:));
				sessionTable.session = ses(3,j)';
			end

			% Get list of session scans
			scan = cell(4, size(ses,2));
			for i=1:size(scan,2)
				scan(:,i) = listScanFiles(this, ses(:,i));
			end
			scan = [scan{:}];

			% Get list of group scans
			grp = listSubjectDirectories(this, "group-");
			ses = cell(1, size(grp,2));
			for i=1:size(ses,2)
				ses{i} = listSessionDirectories(this, "group-", grp(:,i));
			end
			ses = [ses{:}];
			if ~isempty(ses)
				ses(2:4,:) = string(missing);
				ses(5,:) = "";
				gscan = cell(4, size(ses,2));
				for i=1:size(gscan,2)
					gscan(:,i) = listScanFiles(this, ses(:,i));
				end
				gscan = [gscan{:}];
				scan = [scan, gscan];
			end

			% Identifies entities in scan names and construct scan table
			if ~isempty(scan) && ispc
				scan(1,:) = replace(scan(1,:), "\", "/");
			end
			%scan(1,:) = replace(extractAfter(scan(1,:), folder + filesep), "\", "/");
			scanTable = identifyEntities(this, scan);
			if isempty(scanTable), return; end

			scanTable.imageType = repmat({ni.image.ImageType.empty}, height(scanTable), 1);
			img = scanTable.extension == "nii" | scanTable.extension == "nii.gz";
			scanTable.imageType(img) = {[ni.image.ImageType.Map, ni.image.ImageType.Volume]};
			scanTable.imageType(img & scanTable.scanType ~= ni.database.ScanType.Func & scanTable.suffix == "dseg") = {[ni.image.ImageType.Labels, ni.image.ImageType.Volume]};
			scanTable.imageType(img & scanTable.scanType == ni.database.ScanType.Func & scanTable.suffix == "bold") = {[ni.image.ImageType.TimeSeries, ni.image.ImageType.Volume]};
			scanTable.imageType(scanTable.extension == "surf.gii") = {ni.image.ImageType.Surface};
			scanTable.imageType(scanTable.extension == "shape.gii") = {[ni.image.ImageType.Map, ni.image.ImageType.SurfaceData]};
			scanTable.imageType(scanTable.extension == "label.gii") = {[ni.image.ImageType.Labels, ni.image.ImageType.SurfaceData]};
			scanTable.imageType(scanTable.extension == "dtseries.nii") = {[ni.image.ImageType.TimeSeries, ni.image.ImageType.Volume, ni.image.ImageType.SurfaceData]};
			scanTable.imageType(scanTable.extension == "dscalar.nii") = {[ni.image.ImageType.Map, ni.image.ImageType.Volume, ni.image.ImageType.SurfaceData]};
			scanTable.imageType(scanTable.extension == "dlabel.nii") = {[ni.image.ImageType.Labels, ni.image.ImageType.Volume, ni.image.ImageType.SurfaceData]};

			geometricType = replace(scanTable.suffix, "vinflated", "veryinflated");
			hasGeometricType = ismember(geometricType, ["midthickness","pial","white","inflated","veryinflated","flat"]);
			scanTable.geometricType = repmat(ni.space.surface.GeometricType.Unknown, height(scanTable), 1);
			scanTable.geometricType(hasGeometricType) = ni.space.surface.GeometricType(geometricType(hasGeometricType));
		end

		function sub = listSubjectDirectories (this, entityPrefix)
			% sub = [folder; subjectId]
			[~,d] = io.dir(this.folder);
			f = matches(d, entityPrefix + alphanumericsPattern);
			subFolder = d(f);
			subId = extractAfter(subFolder, entityPrefix);
			sub = [subFolder; subId];
		end

		function ses = listSessionDirectories (this, entityPrefix, sub)
			% ses = [folder; subjectId; session; sessionId; prefix];
			[~,d] = io.dir(fullfile(this.folder, sub(1)));
			f = matches(d, "ses-" + alphanumericsPattern);
			sesFolder	= d(f);
			sesId		= extractAfter(d(f), "ses-");
			sesFolder	= fullfile(sub(1), sesFolder);
			compositeId = sub(2) + "_" + sesId;
			prefix		= entityPrefix + sub(2) + "_ses-" + sesId + "_";
			if ~all(f)
				sesFolder	= [sesFolder, sub(1)];
				sesId		= [sesId, ""];
				compositeId = [compositeId, sub(2)];
				prefix		= [prefix, entityPrefix + sub(2) + "_"];
			end
			ses = [sesFolder; repmat(sub(2), size(sesFolder)); sesId; compositeId; prefix];
		end

		function scan = listScanFiles (this, ses)
			% scan = [folder; subjectId; session; sessionId; scanType; name]
			type = ["anat";"func";"dwi";"fmap"];
			fs = filesep;

			scan = cell(size(type));
			for i=1:length(type)
				d = dir(this.folder + fs + ses(1) + fs + type(i) + fs + ses(5) + "*");
				if ~isempty(d)
					scan{i} = [repmat([ses(1:4); type(i)], 1, length(d)); string({d.name})];
				end
			end
		end

		function scan = identifyEntities (this, scan)
			persistent bids_entity bids_key bids_regexp
			if isempty(bids_regexp)
				bids_regexp = [ ...
					"task",				"task", "[a-zA-Z0-9]+"
					"acquisition",		"acq",	"[a-zA-Z0-9]+"
					"contrastAgent",	"ce",	"[a-zA-Z0-9]+"
					"reconstruction",	"rec",	"[a-zA-Z0-9]+"
					"direction",		"dir",	"[a-zA-Z0-9]+"
					"run",				"run",	"[0-9]+"
					"echo",				"echo", "[0-9]+"
					"space",			"space","[a-zA-Z0-9]+"
					"segmentation",		"seg",	"[a-zA-Z0-9]+"
					"resolution",		"res",	"[0-9]"
					"density",			"den",	"[a-zA-Z0-9]+"
					"label",			"label","[a-zA-Z0-9]+"
					"description",		"desc", "[a-zA-Z0-9]+"
					];
				bids_entity = [bids_regexp(:,1); "suffix"; "extension"];
				bids_key = "_" + bids_regexp(:,2)' + "-";
				bids_regexp = "(_" + bids_regexp(:,2) + "-" + bids_regexp(:,3) + ")?";
				bids_regexp = join(bids_regexp, "") + ...
					"_([a-zA-Z0-9]+)\." + ...
					"(nii\.gz|nii|dtseries\.nii|dlabel\.nii|dscalar\.nii|surf\.gii|shape\.gii|label\.gii)$";
			end
			columns = ["id", "folder", "subject", "session", "sessionId", "scanType", bids_entity', "hemiPrefix"];
			if isempty(scan)
				scan = array2table(strings(0, length(columns)), VariableNames=columns);
				if this.isDerivative
					scan.original = strings(0,1);
				end
				return
			end

			% scan = [folder; subjectId; session; sessionId; scanType; name]
			% Collapse scans with separate files per hemisphere
			% (the files of a group start with "hemi-": their prefix is empty)
			scan(7,:) = extractBefore(scan(6,:), "_hemi-");
			withHemi = ~ismissing(scan(7,:));
			scan(6,withHemi) = scan(7,withHemi) + extractAfter(scan(6,withHemi), "_hemi-" + ("L" | "R"));
			groupHemi = startsWith(scan(6,:), "hemi-");
			scan(7,groupHemi) = "";
			scan(6,groupHemi) = extractAfter(scan(6,groupHemi), "hemi-" + ("L" | "R") + "_");
			[~,j] = unique(scan(6,:), 'stable');
			scan = scan(:,j);

			valid = hasBidsOrder(scan(6,:), bids_key);
			if ~all(valid)
				log.warn("Skipped %d scans whose name does not follow the BIDS order of entities, such as %s", sum(~valid), scan(6,find(~valid,1)));
				scan = scan(:,valid);
			end

			tokens = regexp("_" + scan(6,:), bids_regexp, 'tokens', 'once', 'forcecelloutput');
			match  = ~cellfun(@isempty, tokens);
			tokens = cat(1, tokens{:});
			scan   = scan(:, match)';
			if isempty(scan)
				scan = array2table(strings(0, length(columns)), VariableNames=columns);
				if this.isDerivative
					scan.original = strings(0,1);
				end
				return
			end

			scan   = array2table( ...
				[scan(:,6), scan(:,1:5), extractAfter(tokens(:,1:end-2), "-"), tokens(:,end-1:end), scan(:,7)], ...
				VariableNames=columns);
			scan.id = extractBefore(scan.id, "." + scan.extension);
			scan.echo = double(scan.echo);
			%scan.run  = double(scan.run);
			scan.space(ismissing(scan.space)) = "T1w";
			scan.resolution = double(scan.resolution);
			scan.scanType = ni.database.ScanType(scan.scanType);
			scan.density(scan.density == "91k") = "32k";	% Solve ambiguity in "density" BIDS spec
			scan.density = "fsLR" + scan.density;
			scan.density(ismissing(scan.density) & endsWith(scan.extension, "gii")) = "custom";
			scan.density(ismissing(scan.density)) = "unknown";
			[~, space] = enumeration('ni.types.DataSpace');
			[~, density] = enumeration('ni.space.surface.MeshDensity');
			valid = ismember(scan.space, space) & ismember(lower(scan.density), lower(density));
			if ~all(valid)
				log.warn("Skipped %d scans in an unknown space or density, such as %s", sum(~valid), scan.id(find(~valid,1)));
				scan = scan(valid,:);
			end
			scan.space = ni.types.DataSpace(scan.space);
			scan.density = ni.space.surface.MeshDensity(scan.density);
			scan.description(ismissing(scan.description)) = "";

			if this.isDerivative
				scan.original = scan2baseFileName(getBaseScan(scan), true);
			end
		end

		function T = retrieveSessionMetadata (this, sub, sessionIds)
			fileName = fullfile(this.folder, sub(1), "sub-" + sub(2) + "_sessions.tsv");
			if ~isfile(fileName)
				T = table(sessionIds(:), repmat(sub(2), length(sessionIds), 1), 'VariableNames', {'id', 'subject'});
				return;
			end

			T = readtsv(fileName, 'missingData', "n/a");
			if ~any(strcmp(T.Properties.VariableNames, 'session_id'))
				T = table(sessionIds(:), repmat(sub(2), length(sessionIds), 1), 'VariableNames', {'id', 'subject'});
				return;
			end
			T = renamevars(T, 'session_id', 'id');
			T = movevars(T, 'id', 'Before', 1);
			T.subject = repmat(sub(2), height(T), 1);

			ids = sub(2) + "_" + extractAfter(T.id, "ses-");
			ex = ismember(ids, sessionIds);
			T = T(ex,:);
			T.id = ids(ex);

			sessionIds = sessionIds(~ismember(sessionIds, T.id));
			if ~isempty(sessionIds)
				T.id(end+1:end+length(sessionIds)) = sessionIds(:);
			end
		end
	end

	methods (Access = protected)
		function T = retrieveSubjectMetadata (this, subjectIds)
			subjectIds = subjectIds(~ismissing(subjectIds));
			fileName = fullfile(this.folder, "participants.tsv");
			if ~isfile(fileName)
				T = table(subjectIds(:), repmat("default", length(subjectIds), 1), 'VariableNames', {'id','group'});
				return;
			end

			T = readtsv(fileName, 'missingData', "n/a");
			if ~any(strcmp(T.Properties.VariableNames, 'participant_id'))
				T = table(subjectIds(:), repmat("default", length(subjectIds), 1), 'VariableNames', {'id','group'});
				return;
			end
			T = renamevars(T, 'participant_id', 'id');
			T = movevars(T, 'id', 'Before', 1);
			if any(strcmp(T.Properties.VariableNames, 'group'))
				T.group = string(T.group);
			end

			ids = extractAfter(T.id, "sub-");
			ex = ismember(ids, subjectIds);
			T = T(ex,:);
			T.id = ids(ex);

			subjectIds = subjectIds(~ismember(subjectIds, T.id));
			if ~isempty(subjectIds)
				T.id(end+1:end+length(subjectIds)) = subjectIds(:);
			end

			if ~any(strcmp(T.Properties.VariableNames, 'group'))
				T.group = repmat("default", height(T), 1);
			end
		end
	end
end

function flag = hasBidsOrder (name, key)
	flag = true(size(name));
	last = zeros(size(name));
	for i=1:length(key)
		pos = strfind(name, key(i), ForceCellOutput=true);
		found = ~cellfun(@isempty, pos);
		pos = cellfun(@(x)x(1), pos(found));
		flag(found) = flag(found) & pos > last(found);
		last(found) = max(last(found), pos);
	end
end

function scan = getBaseScan (scan)
	scan.space(:)		= ni.types.DataSpace.Unknown;
	scan.resolution(:)	= NaN;
	scan.density(:)		= ni.space.surface.MeshDensity.Unknown;
	scan.label(:)		= string(missing);
	scan.description(:)	= "";
end

function f = scan2baseFileName (scan, suffix)
	f = "sub-" + scan.subject;

	ex = strlength(scan.session) > 0;
	f(ex) = f(ex) + "_ses-" + scan.session(ex);

	ex = ~ismissing(scan.task);
	f(ex) = f(ex) + "_task-" + scan.task(ex);

	ex = ~ismissing(scan.acquisition);
	f(ex) = f(ex) + "_acq-" + scan.acquisition(ex);

	ex = ~ismissing(scan.contrastAgent);
	f(ex) = f(ex) + "_ce-" + scan.contrastAgent(ex);

	ex = ~ismissing(scan.reconstruction);
	f(ex) = f(ex) + "_rec-" + scan.reconstruction(ex);

	ex = ~ismissing(scan.direction);
	f(ex) = f(ex) + "_dir-" + scan.direction(ex);

	ex = ~ismissing(scan.run);
	f(ex) = f(ex) + "_run-" + scan.run(ex);

	ex = ~isnan(scan.echo);
	f(ex) = f(ex) + "_echo-" + scan.echo(ex);

	ex = scan.space ~= ni.types.DataSpace.Unknown & scan.space ~= ni.types.DataSpace.T1w;
	f(ex) = f(ex) + "_space-" + scan.space(ex);

	ex = ~isnan(scan.resolution);
	f(ex) = f(ex) + "_res-" + scan.resolution(ex);

	ex = scan.density == ni.space.surface.MeshDensity.fsLR32k & scan.extension == "dtseries.nii";
	f(ex) = f(ex) + "_den-91k";

	ex = ~ex & scan.density > 1;
	f(ex) = f(ex) + "_den-" + extractAfter(string(scan.density(ex)), "fsLR");

	ex = ~ismissing(scan.label);
	f(ex) = f(ex) + "_label-" + scan.label(ex);

	ex = strlength(scan.description) > 0;
	f(ex) = f(ex) + "_desc-" + scan.description(ex);

	if suffix
		f = f + "_" + scan.suffix;
	end
end

function name = hemiFileNames (scan)
	name = scan.hemiPrefix + "_hemi-" + ["L","R"] + extractAfter(scan.id, strlength(scan.hemiPrefix));
	group = scan.hemiPrefix == "";
	name(group,:) = "hemi-" + ["L","R"] + "_" + scan.id(group,1);
end
