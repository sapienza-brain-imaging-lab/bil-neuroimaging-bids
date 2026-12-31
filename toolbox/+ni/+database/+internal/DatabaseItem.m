classdef (Abstract, HandleCompatible) DatabaseItem
	properties (GetAccess = public, SetAccess = protected)
		database			ni.database.Database
		type(1,1)			string
		id(1,1)				string
	end
	
	properties (Access = protected, Constant, Abstract)
		defaultProps
	end
		
	methods (Access = ?ni.database.Database, Static)
		function this = create (database, type, id)
			arguments
				database(1,1)	ni.database.Database
				type(1,1)		string {mustBeMember(type, ["scan","session","subject","group","task","region"])}
				id(1,:)			string {mustBeNonzeroLengthText}
			end
			
			func = "ni.database." + upper(type{1}(1)) + type{1}(2:end);
			if isempty(id)
				this = feval(func + ".empty", size(id));
				return;
			end
			
			id					= num2cell(id);
			this(length(id))	= feval(func);
			[this.database]		= deal(database);
			[this.type]			= deal(type);
			[this.id]			= id{:};
		end
	end
	
	methods (Access = public, Sealed)
		function value = get (this, props)
			arguments
				this(1,:)		ni.database.internal.DatabaseItem
				props(1,:)		string {mustBeNonzeroLengthText} = string.empty
			end
			
			record = cell(size(this));
			[db, ~, dbidx] = unique([this.database]);
			for i=1:length(db)
				j = i==dbidx;
				record(j) = fetch(db(i), this(1).type, [this(j).id]);
			end
			
			if nargin == 1 && ~isempty(record)
				props = cellfun(@fieldnames, record, 'UniformOutput', false);
				for i=2:length(record)
					props{1} = intersect(props{1}, props{i}, 'stable');
				end
				props = string(props{1});
			end
			
			value = cell(length(this), length(props));
			for i=1:length(props)
				value(:,i) = cellfun(@(x)x.(props(i)), record, 'UniformOutput', false);
			end
			value = cell2table(value, 'VariableNames', props);
		end
		
		function [this, found] = query (this, varargin)
			if isempty(this)
				found = logical.empty;
				return;
			end
			
			assert(isscalar(unique([this.database])), 'You cannot query across items in different databases.');
			found = filter(this(1).database, this(1).type, [this.id], query(varargin));
			this = this(found);
		end
		
		function T = table (this)
			if isempty(this)
				T = table;
			else
				T = this.get(this(1).defaultProps);
			end
		end
		
		function disp (this)
			disp(table(this));
		end
		
		function [a,b,c] = unique (this, varargin)
			[~,b,c] = unique([this.id], varargin{:});
			a = this(b);
		end
	end
end