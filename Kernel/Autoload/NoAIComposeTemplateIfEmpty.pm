# --
# OTOBO is a web-based ticketing system for service organisations.
# --
# Copyright (C) 2019-2026 Rother OSS GmbH, https://otobo.de/
# --
# This program is free software: you can redistribute it and/or modify it under
# the terms of the GNU General Public License as published by the Free Software
# Foundation, either version 3 of the License, or (at your option) any later version.
# This program is distributed in the hope that it will be useful, but WITHOUT
# ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
# FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.
# You should have received a copy of the GNU General Public License
# along with this program. If not, see <https://www.gnu.org/licenses/>.
# --

use Kernel::Output::HTML::ArticleAction::AgentTicketCompose;    ## no critic (Modules::RequireExplicitPackage)

package Kernel::Output::HTML::ArticleAction::AgentTicketCompose;    ## no critic (Modules::RequireFilenameMatchesPackage)

use strict;
use warnings;

our @ObjectDependencies = (
    'Kernel::Config',
    'Kernel::Output::HTML::Layout',
    'Kernel::System::Log',
    'Kernel::System::Queue',
    'Kernel::System::SystemAddress',
    'Kernel::System::Ticket',
    'Kernel::System::EmailAddress',
    'Kernel::System::DynamicField',
    'Kernel::System::DynamicField::Backend',
);

# disable redefine warnings in this scope
{
    no warnings 'redefine';    ## no critic qw(TestingAndDebugging::ProhibitNoWarnings)

    # backup original routines
    my $GetConfig = \&Kernel::Output::HTML::ArticleAction::AgentTicketCompose;

    # remove OTOBOAI answer template if the dynamic field holds the empty answer token
    *Kernel::Output::HTML::ArticleAction::AgentTicketCompose = sub {
        my ( $Self, %Param ) = @_;

        my $EmptyAnswerToken = $Kernel::OM->Get('Kernel::Config')->Get('OTOBOAI::DynamicFieldOTOBOAI::EmptyAnswerToken');

        if ( $EmptyAnswerToken ) {
            my $DynamicFieldName = $Kernel::OM->Get('Kernel::Config')->Get('OTOBOAI::DynamicFieldOTOBOAI') || 'OTOBOAI';
            my $OTOBOAIDFConfig  = $Kernel::OM->Get('Kernel::System::DynamicField')->DynamicFieldGet(
                Name => $DynamicFieldName,
            );
            my $OTOBOAIValue = $Kernel::OM->Get('Kernel::System::DynamicField::Backend')->ValueGet(
                DynamicFieldConfig => $OTOBOAIDFConfig,
                ObjectID           => $Param{Article}->{ArticleID},
            ) || '';

            if ( $OTOBOAIValue eq $EmptyAnswerToken ) {
                my %ReversedAnswers = reverse %{ $Param{StandardTemplates}{Answer} || {} };

                delete $ReversedAnswers{'OTOBOAI Answer Template'};

                $Param{StandardTemplates}{Answer} = { reverse %ReversedAnswers };
            }
        }

        return &{$GetConfig}( $Self, %Param );
    };
}

1;
