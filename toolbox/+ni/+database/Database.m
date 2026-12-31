classdef (Abstract) Database < handle & matlab.mixin.Heterogeneous
	properties (GetAccess = public, SetAccess = protected, AbortSet)
		name(1,1)			string {mustBeNonzeroLengthText} = "Database"
	end

	properties (GetAccess = public, SetAccess = private)
		type(1,1)			string
	end

	methods (Access = protected)
		function this = Database
			this.type = regexprep(class(this), "\w+\.", "");
		end
	end

	methods (Access = public, Sealed)
		function flush (this)
			for i=1:numel(this)
				flushDatabase(this(i));
			end
		end

		function flag = exists (this, id, type)
			arguments
				this(1,1)	ni.database.Database
				id(1,:)		string {mustBeNonzeroLengthText}
				type(1,1)	string {mustBeMember(type, ["scan","session","subject","group","task","region"])}
			end

			switch type
				case "scan"
					flag = scansExist(this, id);
				case "session"
					flag = sessionsExist(this, id);
				case "subject"
					flag = subjectsExist(this, id);
				case "group"
					flag = groupsExist(this, id);
				case "task"
					flag = tasksExist(this, id);
				case "region"
					flag = regionsExist(this, id);
			end
		end

		function scan = scans (this, arg)
			arguments
				this(1,1)	ni.database.Database
			end

			arguments (Repeating)
				arg
			end

			q = query(arg{:});
			id = queryScans(this, q);
			scan = ni.database.internal.DatabaseItem.create(this, "scan", id);
		end

		function ref = items (this, arg)
			arguments
				this(1,1)	ni.database.Database
			end

			arguments (Repeating)
				arg
			end

			q = query(arg{:});
			ref = queryItems(this, q);
		end

		function ses = sessions (this, arg)
			arguments
				this(1,1)	ni.database.Database
			end

			arguments (Repeating)
				arg
			end

			q = query(arg{:});
			id = querySessions(this, q);
			ses = ni.database.internal.DatabaseItem.create(this, "session", id);
		end

		function sub = subjects (this, arg)
			arguments
				this(1,1)	ni.database.Database
			end

			arguments (Repeating)
				arg
			end

			q = query(arg{:});
			id = querySubjects(this, q);
			sub = ni.database.internal.DatabaseItem.create(this, "subject", id);
		end

		function grp = groups (this, arg)
			arguments
				this(1,1)	ni.database.Database
			end

			arguments (Repeating)
				arg
			end

			q = query(arg{:});
			id = queryGroups(this, q);
			grp = ni.database.internal.DatabaseItem.create(this, "group", id);
		end

		function task = tasks (this, arg)
			arguments
				this(1,1)	ni.database.Database
			end

			arguments (Repeating)
				arg
			end

			q = query(arg{:});
			id = queryTasks(this, q);
			task = ni.database.internal.DatabaseItem.create(this, "task", id);
		end

		function region = regions (this, arg)
			arguments
				this(1,1)	ni.database.Database
			end

			arguments (Repeating)
				arg
			end

			q = query(arg{:});
			id = queryRegions(this, q);
			region = ni.database.internal.DatabaseItem.create(this, "region", id);
		end

		function collection = collections (this, query)
			arguments
				this(1,1)				ni.database.Database
				query.subject(1,:)		string {mustBeNonzeroLengthText}
				query.session(1,:)		string {mustBeNonzeroLengthText}
				query.task(1,:)			string {mustBeNonzeroLengthText}
				query.space(1,1)		ni.types.DataSpace = ni.types.DataSpace.MNI152NLin6Asym
				query.meshDensity(1,1)	ni.space.surface.MeshDensity = ni.space.surface.MeshDensity.fsLR32k
				query.description(1,:)	string {mustBeNonzeroLengthText}
			end

			volumeQuery = rmfield(query, 'meshDensity');
			surfaceQuery = rmfield(query, 'space');
			if isfield(surfaceQuery, 'description')
				surfaceQuery = rmfield(surfaceQuery, 'description');
			end

			item = findItems(this, volumeQuery, surfaceQuery);
			if isempty(item)
				collection = ni.reference.Collection.empty;
				return;
			end

			if isfield(query, 'task')
				volumeQuery = rmfield(volumeQuery, 'task');
				surfaceQuery = rmfield(surfaceQuery, 'task');
				volumeQuery.type = ni.types.DatasetType.Map;
				surfaceQuery.type = ni.types.DatasetType.Map;
				item = [item, findItems(this, volumeQuery, surfaceQuery)];
				volumeQuery.type = ni.types.DatasetType.Label;
				surfaceQuery.type = ni.types.DatasetType.Label;
				item = [item, findItems(this, volumeQuery, surfaceQuery)];
				volumeQuery.type = ni.types.DatasetType.Overlay;
				surfaceQuery.type = ni.types.DatasetType.Overlay;
				item = [item, findItems(this, volumeQuery, surfaceQuery)];
				surfaceQuery.type = ni.types.DatasetType.Surface;
				item = [item, findItems(this, [], surfaceQuery)];
			else

			end

			if isfield(query, 'subject') && isscalar(query.subject)
				subject = query.subject;
			else
				subject = "Unknown";
			end
			if isfield(query, 'task')
				nam = join([query.task, string(query.space), string(query.meshDensity)], " - ");
			else
				nam = join([string(query.space), string(query.meshDensity)], " - ");
			end
			if subject ~= "Unknown"
				nam = subject + " (" + nam + ")";
			end

			collection = ni.reference.Collection(nam, ...
				"subject",		subject, ...
				"dataSpace",	query.space, ...
				"meshDensity",	query.meshDensity);
			try %#ok<TRYNC>
				collection.surface		= item([item.type] == ni.reference.Type.Surface);
			end
			try %#ok<TRYNC>
				collection.map			= item([item.type] == ni.reference.Type.Map);
			end
			try %#ok<TRYNC>
				collection.label		= item([item.type] == ni.reference.Type.Label);
			end
			try %#ok<TRYNC>
				collection.timeSeries	= item([item.type] == ni.reference.Type.TimeSeries);
			end
			try %#ok<TRYNC>
				collection.overlay		= item([item.type] == ni.reference.Type.Overlay);
			end
		end
	end

	methods (Access = public)
		function walkthrough (this, callback, arg)
			%WALKTHROUGH        Loop over BOLD scans in the database
			%
			%  WALTHROUGH(DB, FCN) loops over each subject or each scan in
			%  the database and repeatedly calls function FCN passing
			%  the list of selected functional and structural scans.
			%
			%  The function FCN must be declared as:
			%     FCN(SUBJECT, TASK, FUNCIMAGES, STRUCTIMAGES)
			%  where FUNCIMAGES and STRUCTIMAGES are references to all
			%  functional and structural images available for subject
			%  SUBJECT and task TASK.
			%
			%  WALTHROUGH(DB, FCN, 'Property', VALUE, 'Property', VALUE, ...)
			%  allows to specify options for querying the database:
			%
			%    space             analysis space: a member of the ni.types.DataSpace
			%
			%    subjects          limit the query to the given list of subjects
			%
			%    sessions          limit the query to the given list of sessions
			%
			%    tasks             limit the query to the given list of tasks
			%                      enumeration
			%
			%    query             additional parameters to be passed to the
			%                      database query, specified as a query structure

			arguments
				this(1,1)			ni.database.Database
				callback			function_handle
				arg.subjects(1,:)	string {mustBeNonzeroLengthText} = string.empty
				arg.sessions(1,:)	string {mustBeNonzeroLengthText} = string.empty
				arg.tasks(1,:)		string {mustBeNonzeroLengthText} = string.empty
				arg.space(1,1)		ni.types.DataSpace = ni.types.DataSpace.MNI152NLin6Asym
				arg.query(1,1)		struct = struct
			end

			if ~isempty(arg.subjects)
				if isscalar(arg.subjects)
					arg.query.subject = arg.subjects;
				else
					arg.query.subject = query.in(arg.subjects);
				end
			end
			if ~isempty(arg.sessions)
				if isscalar(arg.sessions)
					arg.query.session = arg.sessions;
				else
					arg.query.session = query.in(arg.sessions);
				end
			end
			if ~isempty(arg.tasks)
				if isscalar(arg.tasks)
					arg.query.task = arg.tasks;
				else
					arg.query.task = query.in(arg.tasks);
				end
			end
			arg.query.space = arg.space;
			arg.query.imageType = query.has(ni.image.ImageType.TimeSeries);

			scan = this.scans(arg.query);
			if isempty(scan)
				log.warn('No scan selected.\n');
				return;
			end

			[idx, group] = findgroups(get(scan, ["subject", "task"]));
			group.scans = accumarray(idx, 1);
			disp(" ");
			disp(group);
			disp(" ");

			for i=1:height(group)
				log.info('Subject "%s", task "%s", %d scan(s)\n', group.subject(i), group.task(i), group.scans(i));
				sref = scan(idx==i);
				func = reference(sref);
				struc = reference(anatomy(sref(1)));
				callback(group.subject(i), group.task(i), func, struc);
			end
		end
	end

	methods (Access = ?ni.database.internal.DatabaseItem, Sealed)
		function record = fetch (this, type, id)
			switch type
				case "scan"
					record = fetchScans(this, id);
				case "session"
					record = fetchSessions(this, id);
				case "subject"
					record = fetchSubjects(this, id);
				case "group"
					record = fetchGroups(this, id);
				case "task"
					record = fetchTasks(this, id);
				case "region"
					record = fetchRegions(this, id);
			end
		end

		function found = filter (this, type, id, q)
			switch type
				case "scan"
					found = filterScans(this, id, q);
				case "session"
					found = filterSessions(this, id, q);
				case "subject"
					found = filterSubjects(this, id, q);
				case "group"
					found = filterGroups(this, id, q);
				case "task"
					found = filterTasks(this, id, q);
				case "region"
					found = filterRegions(this, id, q);
			end
		end
	end

	methods (Access = {?ni.database.Scan, ?ni.database.Region}, Sealed)
		function m = getMetadata (this, scan)
			m = cell(size(scan));
			[this, ~, j] = unique(this);
			for i=1:length(this)
				m(i==j) = getScanMetadata(this(i), [scan(i==j).id]);
			end
		end

		function p = getProtocol (this, scan)
			p(length(scan)) = ni.glm.fmri.Protocol;
			[this, ~, j] = unique(this);
			for i=1:length(this)
				p(i==j) = getScanProtocol(this(i), [scan(i==j).id]);
			end
		end

		function fileName = getFileName (this, scan, varargin)
			[this, ~, j] = unique(this);
			f = getScanFileName(this(1), [scan(j==1).id], varargin{:});
			fileName = strings(length([scan.id]), size(f,2));
			fileName(j==1,:) = f;
			for i=2:length(this)
				fileName(i==j,:) = getScanFileName(this(i), [scan(i==j).id], varargin{:});
			end
		end

		function R = getReference (this, scan)
			[this, ~, j] = unique(this);
			for i=1:length(this)
				R(i==j) = getScanReference(this(i), [scan(i==j).id]); %#ok<AGROW>
			end
		end

		function R = getAnatomy (this, scan)
			R = cell(size(scan));
			[this, ~, j] = unique(this);
			for i=1:length(this)
				R(i==j) = getScanSubject(this(i), [scan(i==j).id]);
			end
			if isscalar(R)
				R = R{1};
			end
		end

		function R = getSurface (this, scan)
			R = cell(size(scan));
			[this, ~, j] = unique(this);
			for i=1:length(this)
				R(i==j) = getSurfaceReference(this(i), [scan(i==j).id]);
			end
			if isscalar(R)
				R = R{1};
			end
		end
	end

	methods (Access = protected, Abstract)
		flushDatabase (this)

		flag	= scansExist		(this, id)
		id		= queryScans		(this, q)
		found	= filterScans		(this, id, q)
		record	= fetchScans		(this, id)

		item	= queryItems		(this, q)

		flag	= sessionsExist		(this, id)
		id		= querySessions		(this, q)
		found	= filterSessions	(this, id, q)
		record	= fetchSessions		(this, id)

		flag	= subjectsExist		(this, id)
		id		= querySubjects		(this, q)
		found	= filterSubjects	(this, id, q)
		record	= fetchSubjects		(this, id)

		flag	= groupsExist		(this, id)
		id		= queryGroups		(this, q)
		found	= filterGroups		(this, id, q)
		record	= fetchGroups		(this, id)

		flag	= tasksExist		(this, id)
		id		= queryTasks		(this, q)
		found	= filterTasks		(this, id, q)
		record	= fetchTasks		(this, id)

		flag	= regionsExist		(this, id)
		id		= queryRegions		(this, q)
		found	= filterRegions		(this, id, q)
		record	= fetchRegions		(this, id)

		item	= findItems (this, volumeQuery, surfaceQuery)

		meta	= getScanMetadata	(this, id)
		prot	= getScanProtocol	(this, id)
		name	= getScanFileName	(this, id, varargin)
		ref		= getScanReference	(this, id)
		ref		= getSurfaceReference (this, id)
		id		= getScanSubject	(this, id)
	end
end
