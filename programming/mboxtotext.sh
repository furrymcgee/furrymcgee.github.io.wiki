#!/bin/bash
# https://perldoc.perl.org/open.html
while read -d $'\0' || EOF=$? && [[ $REPLY ]]
do
	<<<$REPLY makeref 2>&- | w3m -dump
	[[ ! $eof ]] && printf \\x0C\\x0A
done < <(
perl -- - \
<<'PERL' ${BASH_ARGV[*]:${MAIL}}
	use open ':std', ':utf8';
	use Mail::Box::Mbox;
	print join "\x00", \
		map { $_->head->get('Date') . "\t" . $_->head->get('From') . "\r" . ($_->isMultipart ? $_->body->part(0) : $_)->body->decoded } Mail::Box::Mbox->new(
			folder => "$ARGV[0]"
		)->messages;
PERL
)
