classdef Filter < mixin.serializable
	properties (Access = public)
		include(1,:)	string = string.empty
		exclude(1,:)	string = string.empty
	end

	methods
		function this = Filter (arg)
			arguments
				arg.?ni.types.Filter
			end

			fn = fieldnames(arg);
			for i=1:length(fn)
				this.(fn{i}) = arg.(fn{i});
			end
		end

		function flag = apply (this, value, arg)
			arguments
				this(1,1)			ni.types.Filter
				value(:,1)			string
				arg.default(1,1)	string {mustBeMember(arg.default,["include","exclude"])} = "include"
			end

			flag = repmat(arg.default == "include", size(value));
			if ~isempty(this.include)
				flag(~ismember(value, this.include)) = false;
			end
			if ~isempty(this.exclude)
				flag(ismember(value, this.exclude)) = false;
			end
		end

		function q = query (this, name)
			arguments
				this(1,1)	ni.types.Filter
				name(1,1)	string
			end

			q = add2query(this, struct, name);
		end

		function q = add2query (this, q, name)
			arguments
				this(1,1)	ni.types.Filter
				q(1,1)		struct
				name(1,1)	string
			end

			if ~isempty(this.include)
				if isscalar(this.include)
					q.(name) = this.include;
				else
					q.(name) = query.in(this.include);
				end
			elseif ~isempty(this.exclude)
				if isscalar(this.exclude)
					q.(name) = query.not(this.exclude);
				else
					q.(name) = query.nin(this.exclude);
				end
			end
		end
	end

	methods (Access = protected)
		function this = decodeObject (this, decoder)
			try
				this.include = getValue(decoder, "string");
			catch
				this = decodeObject@mixin.serializable(this, decoder);
			end
		end
	end
end
