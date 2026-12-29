package io.github.bigunhe.splitbuddy.group;

import io.github.bigunhe.splitbuddy.common.Tokens;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class GroupService {
    private final ExpenseGroupRepository groupRepository;
    private final MemberRepository memberRepository;

    public GroupService(ExpenseGroupRepository groupRepository, MemberRepository memberRepository) {
        this.groupRepository = groupRepository;
        this.memberRepository = memberRepository;
    }

    @Transactional
    public CreatedGroup createGroup(String groupName, String creatorName) {
        String inviteToken = Tokens.newToken();
        String viewToken = Tokens.newToken();

        ExpenseGroup group = groupRepository.save(
                new ExpenseGroup(groupName.trim(), Tokens.sha256(inviteToken), Tokens.sha256(viewToken))
        );
        Member creator = memberRepository.save(new Member(group, creatorName.trim(), true));

        return new CreatedGroup(group, creator, inviteToken, viewToken);
    }

    public record CreatedGroup(ExpenseGroup group, Member creator, String inviteToken, String viewToken) {
    }
}
