classdef DatabaseCache < handle
	properties (GetAccess = public, SetAccess = private)
		name(1,:)	string
		cache		= {}
	end
	
	methods
		function [value, found] = get (this, primaryKey, secondaryKey)
			arguments
				this(1,1)			ni.database.internal.DatabaseCache
				primaryKey(1,1)		string {mustBeNonzeroLengthText}
				secondaryKey(1,1)	string {mustBeNonzeroLengthText}
			end
			
			j = this.name == primaryKey;
			if any(j) && isfield(this.cache{j}, secondaryKey)
				value = this.cache{j}.(secondaryKey);
				found = true;
			else
				log.warn('Key not found in cache: %s.\n', secondaryKey);
				value = [];
				found = false;
			end
		end
		
		function set (this, primaryKey, secondaryKey, value)
			arguments
				this(1,1)			ni.database.internal.DatabaseCache
				primaryKey(1,1)		string {mustBeNonzeroLengthText}
				secondaryKey(1,1)	string {mustBeNonzeroLengthText}
				value
			end
			
			j = this.name == primaryKey;
			if ~any(j)
				this.name(end+1) = primaryKey;
				this.cache{end+1} = struct;
				j = length(this.name);
			end
			this.cache{j}.(secondaryKey) = value;
		end
		
		function remove (this, primaryKey, secondaryKey)
			arguments
				this(1,1)			ni.database.internal.DatabaseCache
				primaryKey(1,1)		string = string(missing)
				secondaryKey(1,1)	string = string(missing)
			end
			
			if ismissing(primaryKey)
				this.name(:) = [];
				this.cache(:) = [];
			else
				j = this.name == primaryKey;
				if any(j)
					if ismissing(secondaryKey)
						this.name(j) = [];
						this.cache(j) = [];
					elseif isfield(this.cache{j}, secondaryKey)
						this.cache{j} = rmfield(this.cache{j}, secondaryKey);
					end
				end
			end
		end
	end
end
