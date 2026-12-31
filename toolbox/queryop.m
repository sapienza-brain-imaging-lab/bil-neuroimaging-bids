classdef (Sealed) queryop
	properties (GetAccess = public, SetAccess = private)
		key
	end
	
	properties (GetAccess = ?query, SetAccess = private)
		evaluationFcn
	end
	
	properties (Access = private)
		validationFcn
		children
	end
	
	methods
		function this = queryop (key, evaluationFcn, arg)
			arguments
				key(1,1)				string
				evaluationFcn(1,1)		function_handle
				arg.match				= []
				arg.children(1,1)		string {mustBeMember(arg.children,["none","single","multiple"])} = "none"
			end
			
			this.key = upper(key.extractBefore(2)) + lower(key.extractAfter(1));
			this.evaluationFcn = evaluationFcn;
			this.validationFcn = mustBeValidationFcnHandle(arg.match);
			this.children = arg.children;
		end
		
		function sref = subsref(this, s)
			switch s(1).type
				case '()'
					sref = query(this, s(1).subs{:});
					if length(s) > 1
						sref = subsref(sref, s(2:end));
					end
				otherwise
					sref = builtin('subsref', this, s);
			end
		end
	end
	
	methods (Access = ?query)
		function [Q, match] = compile (this, varargin)
			Q = query.empty;
			match = [];
			if this.children == "multiple"
				for i=1:length(varargin)
					Q(i) = query(this.validationFcn(varargin{i}));
				end
			else
				if nargin > 2
					matchVal = struct(varargin{:});
				elseif nargin == 2
					matchVal = varargin{1};
				else
					matchVal = [];
				end
				if this.children == "none"
					match = this.validationFcn(matchVal);
				else
					Q = query(this.validationFcn(matchVal));
				end
			end
		end
	end
end

function fcn = mustBeValidationFcnHandle (fcn)
	if isa(fcn, 'function_handle')
		return;
	end
	if isempty(fcn)
		fcn = "any";
	end
	fcn = mustBeValidationFcn(fcn);
end

function fcn = mustBeValidationFcn (fcn)
	arguments
		fcn(1,1)	string
	end
	
	if ismissing(fcn)
		fcn = "any";
	end
	switch fcn
		case "any"
			fcn = @validateAny;
		case "number"
			fcn = @validateNumber;
		case "numbers"
			fcn = @validateNumbers;
		case "numberpair"
			fcn = @validateNumberPair;
		case "string"
			fcn = @validateString;
		case "logical"
			fcn = @validateLogical;
		case "empty"
			fcn = @validateEmpty;
		case "function"
			fcn = @validateFunction;
		case "object"
			fcn = @validateObject;
		otherwise
			error("Invalid query validation function: '%s'.", fcn);
	end
end

function val = validateAny (val)
end

function val = validateNumber (val)
	arguments
		val(1,1)		double {mustBeReal, mustBeFinite}
	end
end

function val = validateNumbers (val)
	arguments
		val(1,:)		double {mustBeReal, mustBeFinite}
	end
end

function val = validateNumberPair (val)
	arguments
		val(1,2)		double {mustBeReal, mustBeFinite}
	end
end

function val = validateString (val)
	arguments
		val(1,1)		string
	end
end

function val = validateLogical (val)
	arguments
		val(1,1)		logical
	end
end

function val = validateEmpty (val)
	assert(isempty(val), 'Invalid argument at position 1. Value must be empty.');
	val = [];
end

function val = validateFunction (val)
	arguments
		val(1,1)		function_handle
	end
end

function val = validateObject (val)
	arguments
		val(1,1)
	end
	
	assert(isstruct(val) || isobject(val) || istable(val), 'Value must be a structure or object or table.');
end