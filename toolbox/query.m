classdef (Sealed) query < matlab.mixin.CustomDisplay
	properties (GetAccess = public, SetAccess = protected)
		key(1,1)			string = "And"
		match
	end
	
	properties (GetAccess = public, SetAccess = private)
		parent(1,:)			query
		children(1,:)		query
	end
	
	properties (Access = private)
		evaluationFcn		= @funcAnd
	end
	
	properties (Access = public, Constant, Hidden)
		field		= queryop("field",		@funcField,			"match", "string")
		eq			= queryop("eq",			@funcIsEqual)
		ne			= queryop("ne",			@funcIsNotEqual)
		or			= queryop("or",			@funcOr,			"children",	"multiple")
		and			= queryop("and",		@funcAnd,			"children",	"multiple")
		none		= queryop("none",		@funcNone,			"children",	"multiple")
		not			= queryop("not",		@funcNot,			"children",	"single")
		in			= queryop("in",			@funcIn)
		nin			= queryop("nin",		@funcNin)
		has			= queryop("has",		@funcHas)
		lt			= queryop("lt",			funcNumeric(@lt),	"match", "number")
		lte			= queryop("lte",		funcNumeric(@le),	"match", "number")
		gt			= queryop("gt",			funcNumeric(@gt),	"match", "number")
		gte			= queryop("gte",		funcNumeric(@ge),	"match", "number")
		mod			= queryop("mod",		funcNumeric(@ismod),"match", "numberpair")
		exists		= queryop("exists",		@funcExists,		"match", "empty")
		regex		= queryop("regex",		@funcRegExp,		"match", "string")
		isa			= queryop("isa",		@funcIsA,			"match", "string")
		size		= queryop("size",		@funcSize,			"match", "number")
		where		= queryop("where",		@funcWhere,			"match", "function")	
	end
	
	methods (Access = public)
		function this = query (operation, varargin)
			if ~nargin
				this = compileQuery(this, struct);
			elseif isa(operation, 'queryop')
				assert(isscalar(operation), 'A query can be defined only by a scalar operation.');
				this = fromOperation(this, operation, varargin{:});
			elseif nargin == 1
				this = compileQuery(this, operation);
			else
				this = compileQuery(this, struct(operation, varargin{:}));
			end
		end
	end

	methods (Access = private)
		function this = fromOperation (this, operation, varargin)
			this.key = operation.key;
			this.evaluationFcn = operation.evaluationFcn;
			[child, this.match] = compile(operation, varargin{:});
			this = addChildren(this, child);
		end
		
		function this = compileQuery (this, match)
			if isa(match, 'query') %#ok<CPROPLC>
				Q = match(:)';
			elseif (isstruct(match) || isobject(match)) && ~isenum(match) && ~isstring(match)
				this.key = "Object";
				qkey = fieldnames(match);
				Q = query.empty;
				for i=1:length(qkey)
					Q(i) = query(query.field, qkey{i});
					Q(i) = addChildren(Q(i), query(match.(qkey{i})));
				end
			else
				Q = query(query.eq, match);
			end
			if isscalar(Q)
				this = Q;
			else
				this = addChildren(this, Q);
			end
		end
	end
	
	methods (Access = public, Sealed)
		function [value, found] = run (this, value)
			arguments
				this(1,1)	query
				value
			end
			
			found = test(this, value);
			if istable(value)
				value = value(found,:);
			else
				value = value(found);
			end
		end
	end
	
	methods (Access = protected)
		function this = addChildren (this, children)
			this.children = [this.children, children];
			[children.parent] = deal(this);
		end
		
		function propgrp = getPropertyGroups (~)
			proplist = {'key', 'match'};
			propgrp = matlab.mixin.util.PropertyGroup(proplist);
		end
		
		function displayScalarObject (this)
			fprintf('  %s.\n\n', matlab.mixin.CustomDisplay.getClassNameForHeader(this));
			fprintf('    %s\n', summary(this));
			dispChildren(this, 1);
		end
	
		function dispChildren (this, level)
			for i=1:length(this.children)
				str = ['    ', repmat('|  ', 1, level - 1), '|- '];
				fprintf('%s%s\n', str, summary(this.children(i)));
				dispChildren(this.children(i), level+1);
			end
		end
   
		function str = summary (this)
			if isempty(this.match)
				str = "";
			elseif isnumeric(this.match)
				str = join(string(this.match));
				if ~isscalar(this.match)
					str = "[" + str + "]";
				end
			elseif ischar(this.match) || isstring(this.match) || iscellstr(this.match)
				str = join('"' + string(this.match) + '"');
				if ~isscalar(this.match)
					str = "[" + str + "]";
				end
			else
				str = sprintf(' <%s object>', class(this.match));
			end
			str = this.key + " " + str;
		end
		
		function success = test (this, item)
			try
				if istable(item)
					%fprintf('Evaluate %s on %d item(s)\n', summary(this), height(item));
				else
					%fprintf('Evaluate %s on %d item(s)\n', summary(this), numel(item));
				end
				success = this.evaluationFcn(this, item);
			catch
				if istable(item)
					success = false(height(item), 1);
				else
					success = false(size(item)); %#ok<CPROPLC>
				end
			end
		end
	end
end

function success = funcField (queryObj, item)
	if iscell(item)
		success = cellfun(@(x)funcField(queryObj, x), item);
	elseif istable(item)
		value = item.(queryObj.match);
		success = test(queryObj.children, value);
	elseif isfield(item, queryObj.match)
		value = {item.(queryObj.match)};
		success = test(queryObj.children, value);
	else
		success = false;
	end
end
		
function success = funcIsEqual (queryObj, value)
	if iscell(value)
		success = cellfun(@(x)isequaln(queryObj.match, x), value);
	elseif istable(value)
		success = false(height(value), 1);
		for i=1:length(success)
			success(i) = isequaln(value(i,:), queryObj.match);
		end
	else
		success = arrayfun(@(x)isequaln(queryObj.match, x), value);
	end
end

function success = funcIsNotEqual (queryObj, value)
	success = ~isequaln(value, queryObj.match);
end

function success = funcOr (queryObj, item)
	if istable(item)
		success = false(height(item), 1);
	else
		success = false(size(item));
	end
	for i=1:length(queryObj.children)
		success(~success) = test(queryObj.children(i), item(~success));
		if all(success)
			return;
		end
	end
end

function success = funcAnd (queryObj, item)
	if istable(item)
		success = true(height(item), 1);
		for i=1:length(queryObj.children)
			success(success) = test(queryObj.children(i), item(success,:));
			if ~any(success)
				return;
			end
		end
	else
		success = true(size(item));
		for i=1:length(queryObj.children)
			success(success) = test(queryObj.children(i), item(success));
			if ~any(success)
				return;
			end
		end
	end
end

function success = funcNone (queryObj, item)
	success = ~funcOr(queryObj, item);
end

function success = funcNot (queryObj, item)
	success = ~test(queryObj.children, item);
end

function success = funcIn (queryObj, item)
	try %#ok<TRYNC>
		success = ismember(item, queryObj.match);
		if isfloat(queryObj.match) && any(isnan(queryObj.match))	% ismember never finds NaN
			success = success | isnan(item);
		end
		return;
	end
	if istable(item)
		success = false(height(item), 1);
		for i=1:length(queryObj.match)
			success(~success) = arrayfun(@(x)isequaln(x, queryObj.match(i)), item(~success,:));
			if all(success)
				return;
			end
		end
	else
		success = false(size(item));
		for i=1:length(queryObj.match)
			success(~success) = arrayfun(@(x)isequaln(x, queryObj.match(i)), item(~success));
			if all(success)
				return;
			end
		end
	end
end

function success = funcNin (queryObj, item)
	success = ~funcIn(queryObj, item);
end

function success = funcHas (queryObj, item)
	if istable(item)
		success = false(height(item), 1);
	elseif iscell(item)
		success = cellfun(@(x)any(ismember(queryObj.match,x)), item);
	else
		success = ismember(item, queryObj.match);
	end
end

function success = funcExists (~, item)
	if istable(item)
		success = true(height(item), 1);
	else
		success = true(size(item));
	end
end

function success = funcRegExp (queryObj, value)
	success = ~isempty(regexp(value, queryObj.match, 'forcecelloutput'));
end

function success = funcIsA (queryObj, value)
	if iscell(value)
		success = cellfun(@(x)isa(x, queryObj.match), value);
	elseif istable(value)
		success = repmat(isa(value, queryObj.match), height(value), 1);
	else
		success = repmat(isa(value, queryObj.match), size(value));
	end
end

function success = funcSize (queryObj, value)
	if iscell(value)
		success = cellfun(@(x)numel(value) == queryObj.match, value);
	elseif istable(value)
		success = false(height(value), 1);
	else
		success = false(size(value));
	end
end

function success = funcWhere (queryObj, value)
	if iscell(value)
		success = cellfun(queryObj.match, value);
	elseif istable(value)
		success = false(height(value), 1);
		for i=1:length(success)
			success(i) = queryObj.match(value(i,:));
		end
	else
		success = arrayfun(queryObj.match, value);
	end
end

function comparator = funcNumeric (fcn)
	comparator = @numericComparator;
	
	function success = numericComparator (queryObj, value)
		if iscell(value)
			success = cellfun(@(x)fcn(x(:)', queryObj.match), value);
		elseif istable(value)
			success = false(height(value), 1);
			for i=1:length(success)
				success(i) = fcn([value{i,:}], queryObj.match);
			end
		else
			success = arrayfun(@(x)fcn(x(:)', queryObj.match), value);
		end
	end
end
	
function flag = ismod (value, match)
	flag = mod(value, match(1)) == match(2);
end